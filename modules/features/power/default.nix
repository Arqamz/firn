# ============================================================================
# Power Management Feature
# ============================================================================
# UPower (battery policy, also feeds shell widgets) and tuned (power profiles).
# Set `mobile = true` on laptops: hibernate on critical battery and honour the
# lid switch; desktops power off instead and ignore the lid.
# ============================================================================
{ config, lib, ... }:
let
  cfg = config.my.features.power;
in
{
  options.my.features.power = {
    enable = lib.mkEnableOption "Power Management Features";
    mobile = lib.mkEnableOption "Mobile/Laptop optimizations";
  };

  config = lib.mkIf cfg.enable {
    services.upower = {
      enable = true;
      usePercentageForPolicy = true;
      percentageLow = 20;
      percentageCritical = 10;
      percentageAction = 5;
      criticalPowerAction = if cfg.mobile then "Hibernate" else "PowerOff";
      ignoreLid = !cfg.mobile;
    };

    services.tuned.enable = true;
  };
}
