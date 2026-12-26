# Chrome on Linux.
{
  pkgs,
  ...
}:
let
  inherit (import ../../lib/wrapping.nix { inherit pkgs; }) pkgAlias;

  # Tools (e.g. Flutter) look for a binary literally named `chromium`.
  ungoogled-as-chromium = pkgAlias "chromium" "${pkgs.ungoogled-chromium}/bin/ungoogled-chromium";
in
{
  environment.systemPackages = with pkgs;
  [
    ungoogled-chromium # Chrome without the spyware.
    ungoogled-as-chromium
  ];

  environment.variables.CHROME_EXECUTABLE = "${ungoogled-as-chromium}/bin/chromium";
}
