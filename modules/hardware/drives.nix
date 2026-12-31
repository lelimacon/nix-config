{
  pkgs,
  ...
}:
{
  # Bootloader.
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  # systemd-boot has no label format option and hardcodes
  # `Generation N <distro> <codename> <label> (Linux ...) built on <date>`.
  # Rewrite the generated menu entry files after bootloader install to keep
  # them compact: `Gen N - build date - <label>` with the label's `.rev`
  # suffix dropped. Applies to the main profile and named profiles like
  # [rescue]; custom labels that don't match the default format are left
  # untouched.
  boot.loader.systemd-boot.extraInstallCommands = ''
    ${pkgs.gnused}/bin/sed -i -E \
      -e 's|^version Generation ([0-9]+) .* ([^ ]+) \(Linux [^)]*\) built on ([0-9-]+)$|version Gen \1 - \3 - \2|' \
      -e '/^version Gen / s|^(version Gen [0-9]+ - [0-9-]+ - .*[0-9]+\.[0-9]+\.[0-9]{8})\.[^.]+$|\1|' \
      /boot/loader/entries/nixos-*.conf
  '';

  # To mount drives automatically.
  services.udisks2.enable = true;
}
