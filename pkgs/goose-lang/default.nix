# Goose (https://github.com/aardappel/goose), from its prebuilt release.
# Named after its Homebrew formula: nixpkgs' `goose` is a database migration tool.
# The binary is still `goose`.
# macOS only: running a program in-process (`goose file.goose`) compiles it with
# the bundled TinyCC against the system's C headers, which NixOS doesn't have
# in /usr/include. On macOS they come from the Xcode command line tools' SDK.
{
  pkgs,
}:
let
  version = "2026.6";
  archives =
  {
    aarch64-darwin = { target = "macos-arm64"; hash = "sha256-VjAGTf5C+rBuQ/GY46N1hs9722bnWzoLpywjwO4bBFI="; };
  };
  archive = archives.${pkgs.stdenv.hostPlatform.system};
in
pkgs.stdenvNoCC.mkDerivation
{
  pname = "goose-lang";
  inherit version;

  src = pkgs.fetchurl
  {
    url = "https://github.com/aardappel/goose/releases/download/v${version}/goose-v${version}-${archive.target}.tar.gz";
    inherit (archive) hash;
  };

  nativeBuildInputs = [ pkgs.makeWrapper ];
  dontBuild = true;
  dontStrip = true;

  # The compiler finds stdlib/, tcclib/ and pkg/ next to its executable, so the
  # archive is kept whole. `goose build` uses Apple's clang.
  installPhase =
  ''
    mkdir -p $out/libexec/goose $out/bin
    cp -r . $out/libexec/goose
    makeWrapper $out/libexec/goose/goose $out/bin/goose \
      --set-default GOOSE_CC /usr/bin/clang
  '';

  meta =
  {
    platforms = builtins.attrNames archives;
    mainProgram = "goose"; # for `nix run`, which otherwise looks for `goose-lang`.
  };
}
