# `nix-build -A package`, `nix-shell` (see shell.nix).
# Uses this repository's pinned nixpkgs-unstable and astal (see ../../.tack).
{
  inputs ? import ../../.tack { },
  pkgs ? import ../../lib/get-pkgs.nix inputs.nixpkgs-unstable builtins.currentSystem,
}:
let
  nativeBuildInputs = with pkgs;
  [
    meson
    ninja
    pkg-config
    gobject-introspection
    wrapGAppsHook4
    blueprint-compiler
    dart-sass
    vala
    #desktop-file-utils
  ];

  buildInputs = with pkgs;
  [
    gtk4
    glib
    #gtk4-layer-shell # linux only.
    #libadwaita # UI library.
    cmake
    #libnma # linux only.

    # For hiding the window.
    #darwin.apple_sdk.frameworks.Cocoa
    #darwin.apple_sdk.frameworks.AppKit
    apple-sdk
    #apple-sdk_26
  ];

  #astalPackages = with inputs.astal.packages.${pkgs.stdenv.hostPlatform.system};
  #[
  #  astal4
  #  battery
  #  wireplumber
  #  network
  #  mpris
  #  powerprofiles
  #  tray
  #  bluetooth
  #];
in
{
  package = pkgs.stdenv.mkDerivation
  {
    name = "drawernator";
    # Without the build folder (see .gitignore).
    src = pkgs.lib.fileset.toSource
    {
      root = ./.;
      fileset = pkgs.lib.fileset.difference ./. (pkgs.lib.fileset.maybeMissing ./out);
    };
    inherit nativeBuildInputs;
    buildInputs = [];
    #buildInputs = astalPackages;
  };

  shell = pkgs.mkShell
  {
    #packages = nativeBuildInputs ++ astalPackages;
    #packages = nativeBuildInputs;
    nativeBuildInputs = nativeBuildInputs;
    buildInputs = buildInputs;

    shellHook =
    ''
      echo "GTK4 + Vala Dev Environment Loaded!"

      # This ensures icons and schemas are found on macOS
      export XDG_DATA_DIRS=$GSETTINGS_SCHEMAS_PATH:$XDG_DATA_DIRS
    '';
  };
}
