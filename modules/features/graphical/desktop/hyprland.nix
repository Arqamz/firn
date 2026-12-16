# ============================================================================
# Hyprland Feature
# ============================================================================
# The Hyprland compositor from its own flake (with its binary cache).
# ============================================================================
{
  config,
  lib,
  pkgs,
  inputs,
  ...
}:
let
  cfg = config.my.features.graphical.desktop.hyprland;
in
{
  options.my.features.graphical.desktop.hyprland.enable =
    lib.mkEnableOption "Hyprland Window Manager";

  config = lib.mkIf cfg.enable {
    my.features.graphical.desktop.wayland.enable = true;

    nix.settings = {
      substituters = [ "https://hyprland.cachix.org" ];
      trusted-public-keys = [ "hyprland.cachix.org-1:a7pgxzMz7+chwVL3/pzj6jIBMioiJM7ypFP8PwtkuGc=" ];
    };

    programs.hyprland = {
      enable = true;
      package = inputs.hyprland.packages.${pkgs.stdenv.hostPlatform.system}.hyprland;
    };
  };
}
