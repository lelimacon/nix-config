{
  config,
  lib,
  ...
}:
{
  # Enable flakes.
  nix.settings.experimental-features = [ "nix-command" "flakes" ];

  # Set Git commit hash for darwin-version.
  system.configurationRevision = config.src.rev;

  # Short Git revision as a NixOS tag, shown in nixos-version and boot labels.
  system.nixos.tags =
    lib.optionals
      (lib.isString config.src.rev && builtins.match "[0-9a-f]{7}.*" config.src.rev != null)
      [ (builtins.substring 0 7 config.src.rev) ];
}
