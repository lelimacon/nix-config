{
  inputs,
  pkgs,
  ...
}:
let
  astal = inputs.astal.packages.${pkgs.stdenv.hostPlatform.system};
in
pkgs.mkShell
{
  description = "GTK (Vala + Astal).";

  # To run GNOME Builder :
  # $ develop <path> gtk gnome-builder
  buildInputs = with pkgs;
  [
    gnome-builder # IDE.
    vala # language.
    dart-sass # scss, css preprocessor.
    #glib # GNOME core library.
    gobject-introspection # GObject bindings for other languages (e.g. Vala).
    meson ninja pkg-config # build tools.

    # Astal toolkit.
    astal.io
    astal.astal3
    astal.battery
    astal.wireplumber
    astal.network
    astal.tray
    astal.mpris
    astal.hyprland
  ];
}
