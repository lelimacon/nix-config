{
  tack,
  outputs,
  rev,
}:
let
  get-pkgs = import ./get-pkgs.nix;

  base-inputs = tack { };

  # Evaluate config to apply the default options.
  eval-host-config = nixpkgs: host-config: (nixpkgs.lib.evalModules { modules = [ host-config ]; }).config;
in
{
  # Host system configuration, from `dir` (`host-config.nix` and
  # `system-configuration.nix`), for nix-darwin or NixOS based on `host.system`.
  # `overrides` swaps pins for host-specific ones (e.g. `nixpkgs`), which
  # every pin following them picks up, like a flake's `follows`.
  mkHost = dir: overrides:
    let
      inputs = tack { overrides = builtins.mapAttrs (_: pin: base-inputs.${pin}) overrides; };
      inherit (inputs) nixpkgs nixpkgs-unstable;

      host-config = import (dir + "/host-config.nix");
      system = host-config.host.system;
      isDarwin = nixpkgs.lib.hasSuffix "-darwin" system;

      pkgs = get-pkgs nixpkgs system;
      pkgs-unstable = get-pkgs nixpkgs-unstable system;

      # Rebuilt per host (rather than reusing the repository's `packages`)
      # so `pkgs-wrappers` can use that host's `host-config`.
      local-pkgs = import ./local-pkgs.nix { inherit (inputs) wrappers; };
      pkgs-ext = local-pkgs.pkgs-ext { inherit pkgs; };
      pkgs-wrappers = local-pkgs.pkgs-wrappers { inherit pkgs pkgs-unstable; config = eval-host-config nixpkgs host-config; };

      # `nixpkgs.pkgs` marks it external, so NixOS skips building an unused copy.
      # It also makes `pkgs` available as a module argument, so it must NOT be
      # added to `specialArgs` (that triggers an evaluation warning in
      # nixos/lib/eval-config.nix). Same logic for nix-darwin.
      pkgs-module = { nixpkgs.pkgs = pkgs; };

      src-module =
      {
        src.path = dir;
        src.rev = rev;
      };

      mkSystem = if isDarwin then inputs.nix-darwin.lib.darwinSystem else nixpkgs.lib.nixosSystem;
      hjem-module = if isDarwin then inputs.hjem.darwinModules.default else inputs.hjem.nixosModules.default;
    in
    mkSystem
    {
      modules =
      [
        host-config
        pkgs-module
        src-module
        hjem-module
        (dir + "/system-configuration.nix")
      ];
      specialArgs = { inherit inputs outputs pkgs-unstable pkgs-ext pkgs-wrappers; };
    };
}
