{
  pkgs,
  ...
}:
let
  # Default GHC, the one haskell-language-server is built for.
  ghc = pkgs.haskellPackages.ghc;
in
pkgs.mkShell
{
  description = "Haskell.";

  buildInputs = with pkgs;
  [
    ghc
    cabal-install # build tool.
    haskell-language-server # language server.
    hlint # linter.
    ormolu # formatter.
  ];

  shellHook =
  ''
    export GHC_VERSION="$(ghc --numeric-version)"
    export CABAL_VERSION="$(cabal --numeric-version)"
    export HLS_VERSION="$(haskell-language-server-wrapper --numeric-version 2>/dev/null)"

    echo "GHC    $GHC_VERSION"
    echo "Cabal  $CABAL_VERSION"
    echo "HLS    $HLS_VERSION"
  '';
}
