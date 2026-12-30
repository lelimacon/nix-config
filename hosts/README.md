# Host system configuration

Hosts are device-based configuration that cherry-pick modules (`../modules/`).

Each host is registered in `../default.nix` (`darwinConfigurations`/`nixosConfigurations`), with the nixpkgs pins it builds against.
