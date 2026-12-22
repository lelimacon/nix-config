# Index of all dev shells.
{
  pkgs,
  pkgs-unstable,
  ...
}:
let
  baml-shell = import ./baml.nix { inherit pkgs; };
  beam-shell = import ./beam.nix { inherit pkgs; };
  brainfuck-shell = import ./brainfuck.nix { inherit pkgs; };
  carbon-shell = import ./carbon { inherit pkgs; };
  dotnet-shell = import ./dotnet.nix { inherit pkgs; };
  go-shell = import ./go.nix { inherit pkgs; };
  haskell-shell = import ./haskell.nix { inherit pkgs; };
  janet-shell = import ./janet.nix { inherit pkgs; };
  odin-shell = import ./odin.nix { inherit pkgs pkgs-unstable; };
  verse-shell = import ./verse { inherit pkgs; };
  roc-shell = import ./roc.nix { inherit pkgs pkgs-unstable; };
  web-shell = import ./web.nix { inherit pkgs; };
in
{
  baml = baml-shell;
  beam = beam-shell;
  brainfuck = brainfuck-shell;
  carbon = carbon-shell;
  dotnet = dotnet-shell;
  go = go-shell;
  haskell = haskell-shell;
  janet = janet-shell;
  odin = odin-shell;
  verse = verse-shell;
  roc = roc-shell;
  web = web-shell;

  # Combined shells.
  beam-web = pkgs.mkShell
  {
    # TODO: Find description field.
    #description = "Beam + Web";
    inputsFrom = [ beam-shell web-shell ];
  };
}
