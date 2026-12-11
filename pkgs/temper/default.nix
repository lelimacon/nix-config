# Temper (https://github.com/temperlang/temper), from its prebuilt release.
# The release bundles its own JRE next to `temper.jar`; only the jar is kept and
# run with the JDK from nixpkgs, so the macOS archive serves every platform.
{
  pkgs,
}:
let
  version = "0.6.0";
in
pkgs.stdenvNoCC.mkDerivation
{
  pname = "temper";
  inherit version;

  src = pkgs.fetchzip
  {
    url = "https://github.com/temperlang/temper/releases/download/v${version}/temper-v${version}-mac-arm64.tgz";
    hash = "sha256-zGEs9hsLS3PVoBIol/fKzIIFfzd/tpTkyeDxBL+rKaI=";
  };

  nativeBuildInputs = [ pkgs.makeWrapper ];

  installPhase =
  ''
    runHook preInstall

    install -Dm644 temper.jar $out/lib/temper/temper.jar
    makeWrapper ${pkgs.jdk21_headless}/bin/java $out/bin/temper \
      --add-flags "-jar $out/lib/temper/temper.jar"

    runHook postInstall
  '';
}
