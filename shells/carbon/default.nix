{
  pkgs,
  ...
}:
let
  # Same nightly as pkgs/carbon, which Linux hosts can use natively.
  version = "0.0.0-0.nightly.2026.12.21";
  sha256 = "c08d6cd3039c19e73835e0d134f79b153de821cfd15c96520ce31bbc6e216183";
  image = "carbon:${version}";

  # Runs a command in a throwaway x86_64 container, building the image on first use.
  # The current directory is mounted read-write and files are created as the
  # current user. Uses `docker` from the system (Colima or the Podman alias).
  # Colima only shares the home directory, so this works under ~ only.
  #
  # `carbon link` builds its runtimes (libc++, libunwind, ...) on first use, which
  # takes ~10 minutes under emulation. They go to $XDG_CACHE_HOME/carbon_runtimes,
  # so a host directory is mounted there to keep them across runs and projects.
  # Carbon won't create that directory itself: without it, it falls back to a
  # temporary one and rebuilds on every link.
  run-in-image = name: command: pkgs.writeShellApplication
  {
    inherit name;
    text =
    ''
      if ! docker image inspect "${image}" > /dev/null 2>&1; then
        echo "Building ${image} (first run only)..." >&2
        docker build --platform linux/amd64 --tag "${image}" \
          --build-arg CARBON_VERSION="${version}" --build-arg CARBON_SHA256="${sha256}" \
          - < ${./Dockerfile} >&2
      fi

      tty=()
      if [ -t 0 ] && [ -t 1 ]; then tty=(--tty); fi

      # Always under ~, which Colima shares (see above).
      cache="$HOME/.cache/carbon"
      mkdir -p "$cache/carbon_runtimes"
      # Carbon refuses a cache directory others can read.
      chmod 700 "$cache/carbon_runtimes"

      exec docker run --rm --interactive "''${tty[@]}" --platform linux/amd64 \
        --network none --read-only --tmpfs /tmp \
        --user "$(id -u):$(id -g)" --env HOME=/tmp \
        --volume "$cache:/cache" --env XDG_CACHE_HOME=/cache \
        --volume "$PWD:/work" \
        "${image}" ${command} "$@"
    '';
  };
in
pkgs.mkShell
{
  description = "Carbon (Linux toolchain, in Docker).";

  buildInputs =
  [
    (run-in-image "carbon" "carbon") # `carbon compile hello.carbon`, ...
    (run-in-image "carbon-exec" "") # run built programs: `carbon-exec ./hello`.
  ];

  shellHook =
  ''
    echo "Carbon  ${version}"
  '';
}
