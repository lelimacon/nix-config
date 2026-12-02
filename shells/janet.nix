{
  pkgs,
  ...
}:
let
  janet = pkgs.janet;
in
pkgs.mkShell
{
  description = "Janet programming language.";

  buildInputs =
  [
    janet
  ];

  shellHook =
  ''
    echo "Janet  $(${janet}/bin/janet --version)"
  '';
}
