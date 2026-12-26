# Bend 2 (https://github.com/bendlang/bend), from its prebuilt release.
# Copied from upstream's flake.nix, which their release script bumps on every
# release: to update, copy `ver` and the `sha256` values from there.
# (nixpkgs' `bend` is the older Bend 1.)
{
  pkgs,
}:
let
  version = "2.0.41";
  archives =
  {
    aarch64-darwin = { target = "darwin-arm64"; sha256 = "b3a18025cd441230238c7e973703732686761b7d6dc7a365397174865606d8b9"; };
    aarch64-linux = { target = "linux-arm64"; sha256 = "1e4b6a30b60b5f0186d69230a3d1ffacf7fb01d00e40573880a0c44e6074ee00"; };
    x86_64-linux = { target = "linux-x64"; sha256 = "dd76436bd4f9fca944ca3a9afe5c4bfeb1d0049ec82186f174da470ffb73e25b"; };
  };
  archive = archives.${pkgs.stdenv.hostPlatform.system};
in
pkgs.stdenv.mkDerivation
{
  pname = "bend";
  inherit version;

  src = pkgs.fetchurl
  {
    url = "https://github.com/bendlang/bend/releases/download/v${version}/bend-${version}-${archive.target}.tar.gz";
    inherit (archive) sha256;
  };

  # On Linux, patches the bundled Bun executable to find the store's glibc.
  nativeBuildInputs = [ pkgs.makeWrapper ]
    ++ pkgs.lib.optional pkgs.stdenv.hostPlatform.isLinux pkgs.autoPatchelfHook;
  dontBuild = true;
  dontStrip = true;

  # The executable expects bend2/ and guide/ next to bin/, so the archive is kept
  # whole. `bend -o` needs clang 14+: from nixpkgs on Linux, Apple's on macOS.
  installPhase =
  ''
    mkdir -p $out/libexec/bend $out/bin
    cp -r . $out/libexec/bend
    makeWrapper $out/libexec/bend/bin/bend $out/bin/bend \
      ${if pkgs.stdenv.hostPlatform.isLinux
        then ''--prefix PATH : "${pkgs.lib.makeBinPath [ pkgs.clang ]}"''
        else "--set-default CC /usr/bin/clang"}
  '';
}
