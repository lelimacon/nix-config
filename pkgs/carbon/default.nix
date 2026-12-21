# Carbon (https://github.com/carbon-language/carbon-lang), from its nightly
# toolchain release. Upstream keeps every nightly, so pinning one is stable.
# x86_64 Linux only: that is the only toolchain they publish. Everything (the
# compiler, and its bundled clang and lld) is one `carbon-busybox` executable.
{
  pkgs,
}:
let
  version = "0.0.0-0.nightly.2026.12.21";
in
pkgs.stdenv.mkDerivation
{
  pname = "carbon";
  inherit version;

  src = pkgs.fetchzip
  {
    url = "https://github.com/carbon-language/carbon-lang/releases/download/v${version}/carbon_toolchain-${version}.tar.gz";
    hash = "sha256-ctUHqnZKA/SF/LW76Dh5yCUKtfWcT9jqtsXaQXXhTvY=";
  };

  # Patches `carbon-busybox` to find the store's glibc.
  nativeBuildInputs = [ pkgs.autoPatchelfHook ];
  dontBuild = true;
  dontStrip = true;

  # Kept whole: the executable locates its install tree (core/, llvm/,
  # runtimes/) next to itself, and bin/carbon is a relative symlink to it.
  installPhase =
  ''
    runHook preInstall
    cp -r . $out
    runHook postInstall
  '';

  meta.platforms = [ "x86_64-linux" ];
}
