# Local packages, shared by this repository's own `packages` (default.nix)
# and by each host's system configuration (lib/default.nix).
{
  wrappers,
}:
{
  pkgs-ext = { pkgs }:
    import ../ext/index.nix { inherit pkgs; };

  pkgs-wrappers = { pkgs, pkgs-unstable, config }:
    import ../pkgs/index.nix { inherit pkgs pkgs-unstable wrappers config; };
}
