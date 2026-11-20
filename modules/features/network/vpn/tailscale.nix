# ============================================================================
# Tailscale VPN Feature
# ============================================================================
# Provides Tailscale mesh VPN with optional age-encrypted auth key support
# for automatic tailnet joining on first boot.
#
# Usage:
#   # Use default encrypted auth key
#   my.features.network.vpn.tailscale.enable = true;
#
#   # Disable auth key (manual authentication required)
#   my.features.network.vpn.tailscale = {
#     enable = true;
#     useAuthKeySecret = false;
#   };
#
#   # Override with custom auth key
#   my.features.network.vpn.tailscale.useAuthKeySecret = false;
#   services.tailscale.authKeyFile = pkgs.writeText "custom-key" "tskey-...";
# ============================================================================
{ config, lib, pkgs, ... }:
let
  cfg = config.my.features.network.vpn.tailscale;

  authKeyPath =
    if cfg.auth.mode == "agenix" then
      config.age.secrets.tailscale-authkey.path
    else if cfg.auth.mode == "bootstrap" then
      cfg.auth.bootstrapKey
    else
      null;
in
{
  options.my.features.network.vpn.tailscale = {
    enable = lib.mkEnableOption "Tailscale VPN";

    auth = {
      mode = lib.mkOption {
        type = lib.types.enum [ "agenix" "bootstrap" "manual" ];
        default = "agenix";
        description = ''
          How Tailscale authentication is handled:
          - agenix: use the age-encrypted auth key (default)
          - bootstrap: use a provided ephemeral auth key for initial bootstrapping when agenix isn't available
          - manual: no automatic authentication
        '';
      };

      bootstrapKey = lib.mkOption {
        type = lib.types.nullOr lib.types.path;
        default = null;
        description = "Path to a temporary Tailscale auth key used only for bootstrapping.";
      };
    };
  };

  config = lib.mkIf cfg.enable {
    services.tailscale.enable = true;

    systemd.services.tailscale-autologin = lib.mkIf (authKeyPath != null) {
      wantedBy = [ "multi-user.target" ];
      after = [ "network-online.target" "tailscaled.service" ];
      wants = [ "network-online.target" "tailscaled.service" ];

      serviceConfig = {
        Type = "oneshot";
        RemainAfterExit = true;

        ExecStartPre = ''
          ${pkgs.coreutils}/bin/test -f ${authKeyPath}
          for i in $(seq 1 10); do
            ${pkgs.coreutils}/bin/test -S /var/run/tailscale/tailscaled.sock && break
            sleep 0.5
          done
        '';

        # Only log in when the node actually needs it. `tailscale up` refuses to
        # run on an already-configured node unless every non-default flag (e.g.
        # --accept-routes) is repeated, so an unconditional call failed on every
        # boot after the first.
        ExecStart = pkgs.writeShellScript "tailscale-autologin" ''
          if ${pkgs.tailscale}/bin/tailscale status --peers=false >/dev/null 2>&1; then
            exit 0
          fi
          exec ${pkgs.tailscale}/bin/tailscale up --authkey file:${authKeyPath}
        '';

        # Retry automatically if it fails
        Restart = "on-failure";
        RestartSec = 5;  # wait 5 seconds before retry
      };

      # Start limits belong in [Unit]; in [Service] systemd ignores them, so a
      # failing login used to be retried forever.
      startLimitBurst = 3;
      startLimitIntervalSec = 60;
    };
  };
}
