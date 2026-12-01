{
  pkgs,
  ...
}:
let
  inherit (import ../lib/wrapping.nix { inherit pkgs; }) pkgAlias;
  # Patched to drop the "[yabi] Parsing..." messages and the non-standard
  # debug commands ('#' memory dump, '§' program dump), which become comments.
  # Also reads 0 on EOF instead of crashing.
  yabi = pkgs.haskell.lib.overrideCabal pkgs.haskellPackages.yabi (old: {
    postPatch = (old.postPatch or "") + ''
      sed -i \
        -e '/\[yabi\] Pars/d' \
        -e '/Just MDump/d' \
        -e '/Just PDump/d' \
        -e 's/getChar, hPutStrLn,/getChar, hPutStrLn, isEOF,/' \
        -e 's/char <- getChar/char <- do { eof <- isEOF; if eof then return (chr 0) else getChar }/' \
        yabi.hs
    '';
  });
in
pkgs.mkShell
{
  description = "Brainfuck.";

  buildInputs =
  [
    yabi # interpreter.
    (pkgAlias "bf" "${yabi}/bin/yabi")
  ];

  shellHook =
  ''
    echo "Yabi    ${yabi.version}"
  '';
}
