# Entry point.
#   nix-build -A packages.goland
#   nix develop -f . devShells.dotnet
#   nixos-rebuild switch -f . -A nixosConfigurations.ff08-amd
{
  system ? builtins.currentSystem,
  # Git revision, recorded in hosts (passed by the store copy below).
  rev ? null,
}:
# Re-evaluates from a store copy of the git-tracked files (like a flake), so
# local paths (e.g. `toString ./hardcoded-settings`) point to the store, not
# here. The copy has no .git, so it goes on below (as do nix-tools' `run`).
if builtins.pathExists ./.git then
  let
    src = builtins.fetchGit ./.;
  in
  import "${src}" { inherit system; rev = src.dirtyRev or src.rev or null; }
else
let
  tack = import ./.tack;
  inputs = tack { };
  inherit (inputs) wrappers nixpkgs nixpkgs-unstable;

  get-pkgs = import ./lib/get-pkgs.nix;
  pkgs = get-pkgs nixpkgs system;
  pkgs-unstable = get-pkgs nixpkgs-unstable system;

  lib = import ./lib { inherit tack outputs rev; };

  # Used for this repository's own packages (e.g. `nix-build -A packages.goland`),
  # where there's no real host to pull a `host-config` from.
  # Evaluating the bare options module gives us its built-in defaults
  # (theme, user, ...) without tying it to any specific host.
  default-host-config = (nixpkgs.lib.evalModules { modules = [ ./lib/host-options.nix ]; }).config;

  local-pkgs = import ./lib/local-pkgs.nix { inherit wrappers; };

  outputs =
  {
    # Custom packages, for the current system.
    packages =
      local-pkgs.pkgs-ext { inherit pkgs; }
      // local-pkgs.pkgs-wrappers
      {
        inherit pkgs pkgs-unstable;
        # Keyed off a `host-config` for host-specific customization (e.g. theme
        # colors).
        config = default-host-config;
      };

    # Dev shells, for the current system.
    devShells = import ./shells/index.nix { inherit inputs system pkgs pkgs-unstable; };

    # Hosts, built with `task host:switch`, with their host-specific pins.
    darwinConfigurations =
    {
      air-m4 = lib.mkHost ./hosts/air-m4
      {
        nixpkgs = "nixpkgs-darwin";
        nixpkgs-unstable = "nixpkgs-unstable-darwin";
      };
    };

    nixosConfigurations =
    {
      ff08-amd = lib.mkHost ./hosts/ff08-amd
      {
      };
      ff08-amd-rescue = lib.mkHost ./hosts/ff08-amd-rescue
      {
      };
      surfaceLaptop3 = lib.mkHost ./hosts/surfaceLaptop3
      {
        nixpkgs = "nixpkgs-25-11";
      };
    };
  };
in
outputs
