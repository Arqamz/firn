# ============================================================================
# Waydroid Virtualisation Feature
# ============================================================================
# Android container (LXC-based) integrated with the Wayland compositor.
# Kernel already ships CONFIG_ANDROID_BINDER_IPC / BINDERFS built-in, so no
# extra kernel modules are needed here.
#
# NOTE: this host is AMD (no Intel Houdini ARM translation). Running ARM-only
# apps (most mobile games, incl. Clash Royale) requires a translation layer
# such as libndk, installed separately via waydroid_script after first boot
# - that's not something the nix module can provide.
# ============================================================================
{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.my.features.virtualisation.waydroid;
in
{
  options.my.features.virtualisation.waydroid.enable = lib.mkEnableOption "Waydroid Virtualisation";

  config = lib.mkIf cfg.enable {
    virtualisation.waydroid.enable = true;
  };
}
