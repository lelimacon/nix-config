{
  pkgs,
  wrappers,
  starship,
  ...
}:
let
  configDir = "~/.config/Nushell-nix-wrapper";
  privateConfigPath = "${configDir}/private.config.nu";
  # Pinned store copy of this repo (`toString` would strip the reference and
  # leave us pointing at a GC'd fetchGit path).
  root = "${../..}";
in
wrappers.wrappers.nushell.wrap
{
  inherit pkgs;

  "env.nu".content =
  ''
    $env.STORE_ROOT = "${root}"

    # Starship.
    mkdir ~/.cache/starship
    ${starship}/bin/starship init nu | save --force ~/.cache/starship/init.nu

    # Create the private config if it doesn't exist yet, since `source` in
    # config.nu resolves its path at parse time, before any of config.nu's
    # own statements have run.
    if not ("${privateConfigPath}" | path expand | path exists) {
        mkdir ("${privateConfigPath}" | path expand | path dirname)
        touch ("${privateConfigPath}" | path expand)
    }
  '';

  "config.nu".content =
    (builtins.readFile ./config.nu)
    + ''
      # aws-login must be a custom --env command (not the packaged binary) to export AWS_PROFILE.
      source ${root}/ext/scripts/aws-login.nu

      # Load private config (env.nu creates it if missing).
      source "${privateConfigPath}"

      # Starship.
      source ~/.cache/starship/init.nu
      $env.STARSHIP_CONFIG = "${starship}/starship.toml"

      # Nushell does not source /etc/profile, so nix paths must be added explicitly.
      # Keep wrappers first so sudo resolves correctly on NixOS.
      $env.PATH = ($env.PATH | prepend [
          "/run/wrappers/bin"
          $"/etc/profiles/per-user/($env.USER)/bin"
          "/nix/var/nix/profiles/default/bin"
          "/run/current-system/sw/bin"
          "/usr/local/bin"
          $"($env.HOME)/.local/bin"
      ] | uniq)
    '';
}
