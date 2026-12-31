{
  config,
  lib,
  pkgs,
  ...
}:
{
  imports =
  [
    ../ff08-amd/hardware-configuration.nix
    ../ff08-amd/hardware-overrides.nix

    ../../modules/hardware/drives.nix
    ../../modules/hardware/logind.nix
    ../../modules/hardware/network.nix

    ../../modules/culture.nix
    ../../modules/system-defaults.nix
    ../../modules/users-linux.nix
  ];

  # Keep the same account as the main system, without the docker group.
  users.users.${config.user.name}.extraGroups =
    lib.mkForce [ "networkmanager" "wheel" "input" ];

  environment.systemPackages = with pkgs;
  [
    # Coding agent and its runtime helpers.
    pi-coding-agent
    git
    ripgrep
    fd
    curl
    jq

    # Basic terminal tools.
    vim
    wget
    openssh
  ];

  # https://nixos.wiki/wiki/FAQ/When_do_I_update_stateVersion
  system.stateVersion = "25.05";
}
