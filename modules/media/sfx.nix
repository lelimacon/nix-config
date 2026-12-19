{
  pkgs,
  pkgs-unstable,
  ...
}:
{
  environment.systemPackages = with pkgs;
  [
    musescore
    pkgs-unstable.audacity
    reco # audio recording GUI.
  ];
}
