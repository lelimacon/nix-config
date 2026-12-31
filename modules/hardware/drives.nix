{
  pkgs,
  ...
}:
{
  # Bootloader.
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  # systemd-boot has no label format option and hardcodes
  # `Generation N <distro> <codename> <label> (Linux ...), built on <date>`.
  # Rewrite only newly generated entries (still in the long `Generation ...`
  # form and carrying the git tag) so they display as
  # `<title> (<NixOS version>) [<gen>] on <build date> (<short sha>)`.
  # systemd-boot hides the version when the title is unique (e.g. [rescue]),
  # so put the summary in the title. Keep the hidden version line starting with
  # the NixOS version date: systemd-boot orders entries by version descending,
  # and it treats numeric-leading versions as newer than old `Gen N ...` ones.
  # Existing entries keep whatever format they already have; the second
  # expression just fixes an already-shortened unique-title entry.
  boot.loader.systemd-boot.extraInstallCommands = ''
    ${pkgs.gnused}/bin/sed -i -E \
      -e '1N' \
      -e 's|^title (.*)\nversion Generation ([0-9]+) .* ([0-9a-f]+)-([0-9]+\.[0-9]+\.[0-9]{8})\.[^ ]+ \(Linux [^)]*\), built on ([0-9-]+)$|title \1 (\4) [\2] on \5 (\3)\nversion \4 [\2] \5 \3|' \
      -e 's|^title (.*) \[([^]]+)\]\nversion ([0-9]+\.[0-9]+\.[0-9]{8})\) \[([0-9]+)\] on ([0-9-]+) \(([0-9a-f]+)$|title \1 [\2] (\3) [\4] on \5 (\6)\nversion \3 [\4] \5 \6|' \
      /boot/loader/entries/nixos-*.conf
  '';

  # To mount drives automatically.
  services.udisks2.enable = true;
}
