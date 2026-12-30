# Index of all dev shells.
{
  inputs,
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
  gtk-shell = import ./gtk.nix { inherit inputs pkgs; };
  haskell-shell = import ./haskell.nix { inherit pkgs; };
  janet-shell = import ./janet.nix { inherit pkgs; };
  odin-shell = import ./odin.nix { inherit pkgs pkgs-unstable; };
  verse-shell = import ./verse { inherit pkgs; };
  roc-shell = import ./roc.nix { inherit pkgs pkgs-unstable; };
  rust-shell = import ./rust.nix { inherit pkgs; };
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
  rust = rust-shell;
  web = web-shell;

  # Combined shells.
  beam-web = pkgs.mkShell
  {
    # TODO: Find description field.
    #description = "Beam + Web";
    inputsFrom = [ beam-shell web-shell ];
  };
}
// pkgs.lib.optionalAttrs pkgs.stdenv.hostPlatform.isLinux
{
  # Astal and GNOME Builder are Linux only.
  gtk = gtk-shell;
}
