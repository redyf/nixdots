{
  lib,
  ...
}:
{
  config = lib.mkMerge [
    # Toggle the whole GPU stack (drivers) from the host with
    # myConfig.hardware.nvidia.enable = false; the role stays in meta.nix.
    { myConfig.hardware.nvidia.enable = lib.mkDefault true; }
  ];
}
