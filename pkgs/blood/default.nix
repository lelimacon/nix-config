# Blood (https://github.com/anomalyco/blood), from its prebuilt release.
# Hashes from the release's SHA256SUMS.txt and the v<version> source tarball.
# The archive is kept whole: the compiler finds std-store/ and share/ next to
# itself. On Linux it needs Clang 16+ and, for WebAssembly, wasm-ld, both from
# nixpkgs. On macOS it uses Apple's clang (Xcode Command Line Tools).
{
  pkgs,
}:
let
  inherit (pkgs) lib;
  isLinux = pkgs.stdenv.hostPlatform.isLinux;
  version = "0.0.23";
  archives =
  {
    aarch64-darwin = { target = "macos-arm64"; hash = "sha256-8hGHioWeLCMKlSCSoQsHl5eDr8GNaKsyH06pJ8PjQ1U="; };
    aarch64-linux = { target = "linux-arm64"; hash = "sha256-2RYk4ArHVg0hOxe24ORL0UdxCXGhWk+9aYW/bvtQbX4="; };
    x86_64-linux = { target = "linux-x86_64"; hash = "sha256-Irx7SJZgffwNadq5HbVEFrlDZ7gWRud9EgVPaChm7Jo="; };
  };
  archive = archives.${pkgs.stdenv.hostPlatform.system};

  # Source for re-sealing std-store on Linux: patchelf changes the binary's
  # byte hash, which Blood uses as the compiler identity the store is keyed by.
  std-src = pkgs.fetchurl
  {
    url = "https://github.com/anomalyco/blood/archive/refs/tags/v${version}.tar.gz";
    hash = "sha256-DC/WmbCVJdDK4vMRZylbrqXdhds7E/1DN9tnXAy3Jyw=";
  };

  # The `ui` package compiles C against system headers, which Blood confines to
  # the C compiler's prefix or /usr/include. NixOS has neither, so expose a
  # compiler prefix with merged system headers and Nix library paths.
  uiLibs =
  [
    pkgs.wayland
    pkgs.libxkbcommon
    pkgs.libxcb
    pkgs.wgpu-native
    pkgs.harfbuzz
    pkgs.fontconfig
    pkgs.freetype
    pkgs.dbus
  ];
  # wgpu-native dlopens libvulkan, so its own rpath must find it.
  wgpuNative = pkgs.runCommand "blood-wgpu-native" { nativeBuildInputs = [ pkgs.patchelf ]; }
  ''
    mkdir -p $out/lib
    cp -L ${lib.getLib pkgs.wgpu-native}/lib/libwgpu_native.so $out/lib/
    chmod u+w $out/lib/libwgpu_native.so
    patchelf --add-rpath ${lib.getLib pkgs.vulkan-loader}/lib $out/lib/libwgpu_native.so
  '';
  uiLinkLibs =
  [
    pkgs.wayland
    pkgs.libxkbcommon
    pkgs.libxcb
    wgpuNative
    pkgs.harfbuzz
    pkgs.fontconfig
    pkgs.freetype
    pkgs.dbus
    pkgs.vulkan-loader
  ];
  uiHeaders = pkgs.runCommand "blood-ui-headers" { }
  ''
    mkdir -p $out/include
    ${lib.concatMapStringsSep "\n" (p: ''
      cp -rL --no-preserve=mode ${lib.getDev p}/include/. $out/include/
      chmod -R u+w $out/include
    '') (uiLibs ++ [ pkgs.glibc pkgs.linuxHeaders ])}
    cp -a $out/include $out/include2
  '';
  uiLibFlags = lib.concatMapStringsSep " " (p:
    let dir = "${lib.getLib p}/lib"; in "-L${dir} -Wl,-rpath,${dir}"
  ) uiLinkLibs;
  bloodCc = pkgs.writeShellScript "blood-cc"
  ''
    args=()
    compile=0
    for arg in "$@"; do
      case "$arg" in
        -c|-S|-E|-M|-MM|-fsyntax-only) compile=1; args+=("$arg") ;;
        # `ui` emits `.deplibs` with inline asm; Blood forbids that in fetched
        # packages, though `ui` is its own first-party package.
        -fno-gnu-inline-asm|-fno-asm-blocks) ;;
        *) args+=("$arg") ;;
      esac
    done
    if [ "$compile" = 1 ]; then
      # include2 must be a distinct directory for `include_next` to beat the
      # wrapper's trailing glibc include path.
      exec ${pkgs.clang}/bin/clang \
        -isystem ${uiHeaders}/include \
        -isystem ${uiHeaders}/include/freetype2 \
        -isystem ${uiHeaders}/include/harfbuzz \
        -idirafter ${uiHeaders}/include2 \
        "''${args[@]}"
    else
      exec ${pkgs.clang}/bin/clang ${uiLibFlags} "''${args[@]}"
    fi
  '';
in
pkgs.stdenv.mkDerivation
{
  pname = "blood";
  inherit version;

  src = pkgs.fetchurl
  {
    url = "https://github.com/anomalyco/blood/releases/download/v${version}/blood-${version}-${archive.target}.tar.gz";
    inherit (archive) hash;
  };

  nativeBuildInputs = [ pkgs.makeWrapper ]
    ++ lib.optional isLinux pkgs.autoPatchelfHook;
  buildInputs = lib.optional isLinux pkgs.stdenv.cc.cc.lib;
  dontAutoPatchelf = isLinux;
  sourceRoot = ".";
  dontBuild = true;
  dontStrip = true;

  installPhase =
  ''
    runHook preInstall

    mkdir -p $out/libexec/blood $out/bin
    cp -r . $out/libexec/blood
    ${lib.optionalString isLinux ''
      rm -rf $out/libexec/blood/std-store
      install -Dm755 ${bloodCc} $out/libexec/blood/cc/bin/clang
      ln -s ${uiHeaders} $out/libexec/blood/cc/include
      mkdir -p $out/libexec/blood/cc/lib
      ln -s ${lib.getLib pkgs.llvmPackages.clang-unwrapped}/lib/clang $out/libexec/blood/cc/lib/clang
    ''}

    wrap() {
      makeWrapper $out/libexec/blood/$1 $out/bin/$1 \
        ${if isLinux
          then ''
            --prefix PATH : "${lib.makeBinPath [ pkgs.clang pkgs.lld ]}" \
            --set-default BLOOD_CC "$out/libexec/blood/cc/bin/clang" \
            --set-default BLOOD_WASM_LD "${pkgs.lld}/bin/wasm-ld"
          '' else ''
            --set-default BLOOD_CC /usr/bin/clang
          ''}
    }
    wrap blood
    wrap blood-dev

    runHook postInstall
  '';

  postFixup = lib.optionalString isLinux
  ''
    # Patch the compiler first, then seal a std-store keyed to the patched image.
    autoPatchelf -- "$out"

    work=$(mktemp -d)
    tar -xzf ${std-src} -C "$work" --strip-components=1 \
      "blood-${version}/std" "blood-${version}/package.blood"
    printf 'Workspace {\n    members: ["std"]\n}\n' > "$work/workspace.blood"
    (
      cd "$work"
      export BLOOD_CACHE_DIR="$work/.cache"
      export BLOOD_CC="${pkgs.clang}/bin/clang"
      export BLOOD_WASM_LD="${pkgs.lld}/bin/wasm-ld"
      export PATH="${lib.makeBinPath [ pkgs.clang pkgs.lld ]}:$PATH"
      $out/libexec/blood/blood build --std-store "$out/libexec/blood/std-store"
    )
    rm -rf "$work"
  '';

  meta =
  {
    description = "Fast systems programming language";
    homepage = "https://blood-lang.org";
    license = lib.licenses.mit;
    platforms = builtins.attrNames archives;
    mainProgram = "blood";
  };
}
