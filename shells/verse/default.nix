{
  pkgs,
  ...
}:
let
  # Pinned commit of https://github.com/TimMikeladze/reverse.
  rev = "c6c01be5c9a871c394d092d1c1b88c856e6f999c";
  image = "reverse:${builtins.substring 0 7 rev}";

  # Runs `reverse` in a throwaway container, building the image on first use.
  # The current directory is mounted read-only, with no network access.
  # Uses `docker` from the system (Colima or the Podman alias).
  verse = pkgs.writeShellApplication
  {
    name = "verse";
    text =
    ''
      if ! docker image inspect "${image}" > /dev/null 2>&1; then
        echo "Building ${image} (first run only)..." >&2
        docker build --tag "${image}" --build-arg REVERSE_REV="${rev}" - < ${./Dockerfile} >&2
      fi

      tty=()
      if [ -t 0 ] && [ -t 1 ]; then tty=(--tty); fi

      exec docker run --rm --interactive "''${tty[@]}" \
        --network none --read-only \
        --volume "$PWD:/work:ro" \
        "${image}" "$@"
    '';
  };
in
pkgs.mkShell
{
  description = "Verse (unofficial `reverse` toolchain, in Docker).";

  buildInputs =
  [
    verse
  ];

  shellHook =
  ''
    echo "Reverse ${builtins.substring 0 7 rev}"
  '';
}
