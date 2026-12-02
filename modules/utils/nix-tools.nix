# Nix tools.
{
  inputs,
  pkgs,
  ...
}:
let
  nix-index-database = inputs.nix-index-database.packages.${pkgs.stdenv.hostPlatform.system};
  comma = nix-index-database.comma-with-db;
  nix-index = nix-index-database.nix-index-with-db;
in
{
  environment.systemPackages =
  [
    # General.
    comma # run any program, `$ , fastfetch`.

    # CLI tools.
    pkgs.nix-du # used with alias to generate graph.
    nix-index # find nixos packages.
    pkgs.nix-inspect # not working?
    pkgs.nix-tree
  ];

  environment.shellAliases =
  {
    # TODO: Not found.
    # Depends on graphviz.
    "nix-graph" = "nix-du -s=500MB | dot -Tsvg > store.svg";
  };
}
