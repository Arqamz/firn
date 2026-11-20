# ============================================================================
# Logitech Hardware Feature
# ============================================================================
# OpenLogi, a local-first companion for Logitech HID++ devices (Actions Ring,
# MX Master haptics, ...). nixpkgs' `programs.openlogi` installs the package
# and its udev rules (uaccess on hidraw/uinput); the package itself is the
# patched upstream build from pkgs/openlogi.nix.
#
# nixpkgs' module installs no user service, so the agent is defined here and
# started with the graphical session. A `wantedBy`-only override of the
# packaged unit does not work: NixOS generates a unit without ExecStart that
# shadows the packaged one.
#
# Usage:
#   my.hardware.logitech.enable = true;
# ============================================================================
{ config, lib, ... }:
let
  cfg = config.my.hardware.logitech;
in
{
  options.my.hardware.logitech = {
    enable = lib.mkEnableOption "Logitech HID++ support (OpenLogi)";

    launchAtLogin = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Whether to start the OpenLogi agent with graphical sessions.";
    };
  };

  config = lib.mkIf cfg.enable {
    programs.openlogi.enable = true;

    systemd.user.services.openlogi-agent = {
      description = "OpenLogi background agent";
      wantedBy = lib.optionals cfg.launchAtLogin [ "graphical-session.target" ];
      after = [ "graphical-session.target" ];
      partOf = lib.optionals cfg.launchAtLogin [ "graphical-session.target" ];
      serviceConfig = {
        ExecStart = lib.getExe' config.programs.openlogi.package "openlogi-agent";
        Restart = "on-failure";
        RestartSec = 5;
      };
    };
  };
}
