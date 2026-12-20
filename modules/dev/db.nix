{
  pkgs,
  pkgs-wrappers,
  ...
}:
{
  environment.systemPackages = with pkgs;
  [
    pkgs-wrappers.jetbrains-datagrip
    #pkgs-wrappers.netpad
    #pkgs-wrappers.malloy-cli # Malloy queries from the command line.
    #dbeaver-bin
  ];
}
