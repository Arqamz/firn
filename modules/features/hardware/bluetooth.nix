# ============================================================================
# Bluetooth Hardware Feature
# ============================================================================
# BlueZ Bluetooth stack with power-on-boot and the Blueman GUI manager.
# ============================================================================
{ config, lib, ... }:
let
  cfg = config.my.hardware.bluetooth;
in
{
  options.my.hardware.bluetooth.enable = lib.mkEnableOption "Bluetooth";

  config = lib.mkIf cfg.enable {
    hardware.bluetooth = {
      enable = true;
      powerOnBoot = true;
      settings.General.Experimental = true;
    };

    # GUI manager/applet for pairing and managing devices.
    services.blueman.enable = true;
  };
}
