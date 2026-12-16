# ============================================================================
# Niri Feature
# ============================================================================
# The niri scrollable-tiling compositor, logged into through greetd/tuigreet.
# ============================================================================
{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.my.features.graphical.desktop.niri;
in
{
  options.my.features.graphical.desktop.niri.enable = lib.mkEnableOption "Niri Window Manager";

  config = lib.mkIf cfg.enable {
    my.features.graphical.desktop.wayland.enable = true;

    programs.niri.enable = true;

    environment.systemPackages = with pkgs; [
      tuigreet
      xwayland-satellite # X11 apps under niri
    ];

    # Greetd + tuigreet as the login manager. This lives here rather than in
    # displaymanager/ until session selection is more dynamic.
    services.greetd = {
      enable = true;
      settings.default_session = {
        command = "${lib.getExe pkgs.tuigreet} --time --time-format '%I:%M %p | %a • %h | %F' --cmd niri-session --remember --remember-user-session";
        user = "greeter";
      };
    };
  };
}
