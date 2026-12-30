# Nix tools.
{
  inputs,
  pkgs,
  pkgs-ext,
  ...
}:
let
  inherit (import ../../lib/wrapping.nix { inherit pkgs; }) pkgAlias;

  nix-index-database = inputs.nix-index-database.packages.${pkgs.stdenv.hostPlatform.system};
  comma = nix-index-database.comma-with-db;
  nix-index = nix-index-database.nix-index-with-db;

  # Pins this repository's inputs (see .tack/).
  tack = inputs.tack.packages.${pkgs.stdenv.hostPlatform.system}.default;

  # This repository, as of the last switch.
  root = "${../..}";

  # `dev [shell] [command ...]`: enter or run in one of this repository's dev shells.
  dev = pkgAlias "dev" "${pkgs-ext.develop}/bin/develop ${root}";

  # `run <package> [args ...]`: `nix run` one of this repository's packages.
  # `run help [package]`: show usage, or build the package and print its binary's path.
  run = pkgs.writeShellScriptBin "run"
  ''
    if [ "$1" = "help" ] || [ $# -eq 0 ]; then
      if [ -z "''${2:-}" ]; then
        echo "Usage:"
        echo "  run <package> [args ...]  Run one of nix-config's packages."
        echo "  run help <package>        Print the path of the package's binary."
        exit
      fi
      out="$(nix build --no-link --print-out-paths --file "${root}" "packages.$2" | head -n 1)"
      program="$(nix eval --raw --file "${root}" "packages.$2" --apply 'p: p.meta.mainProgram or (builtins.parseDrvName p.name).name')"
      echo "$out/bin/$program"
      exit
    fi

    package="$1"
    shift
    exec nix run --file "${root}" "packages.$package" -- "$@"
  '';

  # Lists files in ~/.config not managed by Nix.
  nix-dirt = pkgAlias "nix-dirt" "${pkgs-ext.dirt}/bin/dirt --dir ~/.config --verbosity files";

  # Run as a plain script so it uses the system `nix-locate` (with its database),
  # not the database-less one the `what` package bundles.
  what = pkgAlias "what" "${pkgs.bash}/bin/bash ${../../ext/scripts/what.sh}";
in
{
  environment.systemPackages =
  [
    # General.
    comma # run any program, `$ , fastfetch`.

    # Ext.
    pkgs-ext.develop
    dev
    run
    nix-dirt
    what

    # CLI tools.
    pkgs.nix-du # used with alias to generate graph.
    nix-index # find nixos packages.
    pkgs.nix-inspect # not working?
    pkgs.nix-tree
    tack # pin nix inputs.
  ];

  environment.shellAliases =
  {
    # TODO: Not found.
    # Depends on graphviz.
    "nix-graph" = "nix-du -s=500MB | dot -Tsvg > store.svg";
  };
}
