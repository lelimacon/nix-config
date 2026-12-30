{
  pkgs,
  ...
}:
let
  # Bevy (game engine) dependencies, Linux only.
  bevyBuildInputs = with pkgs; pkgs.lib.optionals stdenv.hostPlatform.isLinux
  [
    libxkbcommon libudev-zero
    alsa-lib
    udev
    vulkan-loader
    xorg.libX11 xorg.libXrandr xorg.libXcursor xorg.libXi # for X11.
    wayland # for Wayland.
  ];
in
pkgs.mkShell
{
  description = "Rust (stable).";

  # To run VS Code :
  # $ develop <path> rust codium
  buildInputs = with pkgs;
  [
    openssl
    pkg-config
    rustc
    cargo
  ] ++ bevyBuildInputs;

  # Sources of the standard library (rustup's `rust-src`), for rust-analyzer.
  RUST_SRC_PATH = "${pkgs.rustPlatform.rustLibSrc}";

  shellHook =
  ''
    export LD_LIBRARY_PATH=$LD_LIBRARY_PATH:${pkgs.lib.makeLibraryPath bevyBuildInputs}
    rustc --version
    cargo --version
  '';
}
