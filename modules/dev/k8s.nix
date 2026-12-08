# AWS development tools.
{
  pkgs,
  ...
}:
{
  environment.systemPackages =
  [
    pkgs.kubectl
  ];
}
