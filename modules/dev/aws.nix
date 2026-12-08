# AWS development tools.
{
  pkgs,
  pkgs-unstable,
  #pkgs-ext,
  ...
}:
{
  environment.systemPackages =
  [
    pkgs-unstable.awscli2 # AWS CLI unified tool.
    pkgs.ssm-session-manager-plugin

    (pkgs-unstable.aws-sam-cli.overrideAttrs (old: {
      disabledTests = (old.disabledTests or []) ++ [
        # Broken with Python 3.14 in 1.163.0.
        "test_toml_invalid_file_name"
      ];
    })) # CLI tool for local development and testing.

    #pkgs-ext.aws-login # Sourced from Nushell's config.
  ];

  environment.variables =
  {
    "AWS_CONFIG_FILE" = "~/.config/aws/config.toml";
    "AWS_SHARED_CREDENTIALS_FILE" = "~/.config/aws/credentials.toml";
  };
}
