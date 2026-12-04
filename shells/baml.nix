{
  pkgs,
  ...
}:
let
  inherit (import ../lib/wrapping.nix { inherit pkgs; }) pkgAlias;

  # Prebuilt BAML language toolchain from GitHub releases
  # (https://github.com/BoundaryML/baml/releases).
  # Linux uses the static musl builds, which need no patching on NixOS.
  version = "0.26.0";
  targets =
  {
    aarch64-darwin = { triple = "aarch64-apple-darwin"; hash = "sha256-CgZ/MaYkxA4lGzvPhW8UBUiJ9jdhALNfp0dUkKB2tWE="; };
    aarch64-linux = { triple = "aarch64-unknown-linux-musl"; hash = "sha256-Vx7b2genKz+Xs9ToCiFXZHdo1mrujXol//R9Cq9UrpY="; };
    x86_64-linux = { triple = "x86_64-unknown-linux-musl"; hash = "sha256-gHLY8PSXj1yWebtyfQXLAVkiK+C/YZ0Qi7YQlwh+0rA="; };
  };
  target = targets.${pkgs.stdenv.hostPlatform.system};

  baml = pkgs.stdenvNoCC.mkDerivation
  {
    pname = "baml-language";
    inherit version;

    src = pkgs.fetchurl
    {
      url = "https://github.com/BoundaryML/baml/releases/download/baml-language-${version}/baml-language-${version}-${target.triple}.tar.gz";
      inherit (target) hash;
    };
    sourceRoot = ".";

    # Install every executable in the archive, whatever its layout.
    installPhase =
    ''
      runHook preInstall
      find . -type f -perm -u+x -exec install -Dm755 -t $out/bin {} +
      runHook postInstall
    '';
  };
in
pkgs.mkShell
{
  description = "BAML language.";

  buildInputs =
  [
    baml
    (pkgAlias "baml" "${baml}/bin/baml-cli") # name used in its own help and docs.
  ];

  shellHook =
  ''
    export BAML_TELEMETRY=off

    echo "BAML  ${version}"
  '';
}
