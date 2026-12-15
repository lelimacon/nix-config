{
  ...
}:
{
  imports =
  [
    #../../modules/hardware/audio.nix
    #../../modules/hardware/bluetooth.nix
    #../../modules/hardware/drives.nix
    #../../modules/hardware/laptop.nix
    #../../modules/hardware/logind.nix
    ../../modules/hardware/mac.nix
    #../../modules/hardware/network.nix
    #../../modules/hardware/printing.nix

    #../../modules/culture.nix
    ../../modules/fonts.nix
    ../../modules/system-defaults.nix
    ../../modules/users-darwin.nix

    #../../modules/desktop/gnome.nix
    ../../modules/desktop/mac.nix

    ../../modules/dev/ai.nix
    #../../modules/dev/ai-local.nix
    #../../modules/dev/android.nix
    ../../modules/dev/aws.nix
    ../../modules/dev/beam.nix
    ../../modules/dev/benchmarking.nix
    ../../modules/dev/console.nix
    ../../modules/dev/containerization-docker-darwin.nix
    #../../modules/dev/containerization-podman-darwin.nix
    ../../modules/dev/db.nix
    #../../modules/dev/dotnet.nix
    #../../modules/dev/flutter-darwin.nix
    #../../modules/dev/gamedev.nix
    ../../modules/dev/general.nix
    ../../modules/dev/go.nix
    #../../modules/dev/gtk.nix
    ../../modules/dev/java.nix
    ../../modules/dev/k8s.nix
    ../../modules/dev/nix.nix
    #../../modules/dev/rust.nix
    ../../modules/dev/temper.nix
    ../../modules/dev/versioning.nix
    ../../modules/dev/web.nix

    ../../modules/media/docs-darwin.nix
    #../../modules/media/emulation.nix
    #../../modules/media/flatpak.nix
    #../../modules/media/games.nix
    #../../modules/media/gfx.nix
    ../../modules/media/music.nix
    #../../modules/media/sfx.nix
    #../../modules/media/steam.nix
    #../../modules/media/torrent.nix
    #../../modules/media/video.nix

    ../../modules/social/chrome-darwin.nix
    ../../modules/social/firefox.nix
    ../../modules/social/ladybird.nix
    #../../modules/social/play.nix
    ../../modules/social/slack.nix
    #../../modules/social/teams.nix

    ../../modules/utils/graphviz.nix
    #../../modules/utils/locate.nix
    ../../modules/utils/monitoring-darwin.nix
    #../../modules/utils/nix-ld.nix # NixOS only, no darwin equivalent.
    ../../modules/utils/nix-tools.nix
    ../../modules/utils/password-manager.nix
  ];

  # https://nix-darwin.github.io/nix-darwin/manual/index.html#opt-system.stateVersion
  system.stateVersion = 6;

  #nix.extraOptions = ''
  #  auto-optimise-store = true
  #  extra-platforms = x86_64-darwin aarch64-darwin
  #'';
}
