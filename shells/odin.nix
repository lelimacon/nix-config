{
  pkgs,
  pkgs-unstable,
  ...
}:
let
  # From unstable: stable's Odin has no macOS build in the binary cache, and
  # building it from source fails against newer Apple SDKs.
  odin = pkgs-unstable.odin;
in
pkgs.mkShell
{
  description = "Odin programming language.";

  buildInputs =
  [
    odin
    pkgs-unstable.ols # language server.
  ];

  shellHook =
  ''
    echo "Odin   $(${odin}/bin/odin version | cut -d' ' -f3)"
  '';
}
