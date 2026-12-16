# ============================================================================
# Wayland Compositor Base
# ============================================================================
# What every standalone Wayland compositor here (niri, Hyprland) needs and a
# full desktop environment would otherwise bring: a terminal, screenshot and
# clipboard tools, and native-Wayland Electron/Chromium apps. Enabled by the
# compositor modules, not by hosts.
# ============================================================================
{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.my.features.graphical.desktop.wayland;
in
{
  options.my.features.graphical.desktop.wayland.enable =
    lib.mkEnableOption "base tooling for standalone Wayland compositors";

  config = lib.mkIf cfg.enable {
    environment.systemPackages = with pkgs; [
      foot
      gpu-screen-recorder
      grim
      slurp
      swappy
      wl-clipboard
      cliphist
    ];

    # Run Electron/Chromium apps natively on Wayland
    environment.sessionVariables.NIXOS_OZONE_WL = "1";
  };
}
