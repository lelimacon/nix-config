{
  pkgs,
  pkgs-unstable,
  ...
}:
pkgs.mkShell
{
  description = "Roc language.";

  buildInputs =
  [
    pkgs-unstable.roc
  ];

  shellHook =
  ''
    export ROC_VERSION="$(roc version | awk '{print $NF}')"

    echo "Roc  $ROC_VERSION"
  '';
}
