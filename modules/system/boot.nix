{
  pkgs,
  config,
  lib,
  inputs,
  ...
}:

let
  cfg = config.myConfig.system.boot;
in
{
  imports = [ inputs.lanzaboote.nixosModules.lanzaboote ];

  options.myConfig.system.boot = {
    enable = lib.mkEnableOption "boot";
    # Replaces GRUB with systemd-boot + signed UKIs. Keys: `sudo sbctl create-keys`.
    secureBoot.enable = lib.mkEnableOption "Secure Boot via lanzaboote";
  };

  config = lib.mkIf cfg.enable {
    boot = {
      kernelModules = [
        "v4l2loopback"
      ];
      extraModulePackages = with config.boot.kernelPackages; [ v4l2loopback ]; # loopback module to make OBS virtual camera work
      supportedFilesystems = [ "ntfs" ];
      loader = {
        timeout = 10;
        efi = {
          canTouchEfiVariables = true;
        };
        grub = {
          enable = !cfg.secureBoot.enable;
          device = "nodev";
          efiSupport = true;
          useOSProber = true;
          configurationLimit = 8;
          theme =
            pkgs.fetchFromGitHub {
              owner = "Lxtharia";
              repo = "minegrub-theme";
              rev = "040b163268be6e7cf743ba990177525dc47ed944";
              sha256 = "0fc0ypaha22vv79izc1r2w3sb12ky256v31rs5lrhzrg002b3ibd";
            }
            + "/minegrub";
        };
      };
    };
    environment.systemPackages = [
      pkgs.sbctl
      pkgs.efibootmgr
    ]
    ++ lib.optional (!cfg.secureBoot.enable) pkgs.os-prober;

    # lanzaboote replaces the systemd-boot module; Windows on the same ESP is listed by systemd-boot itself.
    boot.loader.systemd-boot.enable = lib.mkIf cfg.secureBoot.enable (lib.mkForce false);
    boot.lanzaboote = lib.mkIf cfg.secureBoot.enable {
      enable = true;
      pkiBundle = "/var/lib/sbctl";
      configurationLimit = 8; # unlimited by default; the ESP is small
    };
  };
}
