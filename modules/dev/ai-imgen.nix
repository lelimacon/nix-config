# Local image generation/editing.
{
  pkgs-wrappers,
  ...
}:
{
  environment.systemPackages =
  [
    pkgs-wrappers.invokeai
  ];
}
