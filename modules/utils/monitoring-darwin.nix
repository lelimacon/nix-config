{
  pkgs,
  ...
}:
{
  environment.systemPackages = with pkgs;
  [
    bottom # process monitor TUI.
    # dgop: Linux-only since nixpkgs 26.11 (renamed dux-gop).
  ];
}
