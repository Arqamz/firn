# ============================================================================
# Tailscale VPN Feature
# ============================================================================
# Provides Tailscale mesh VPN with optional age-encrypted auth key support
# for automatic tailnet joining.
#
# Joining is done by nixpkgs' `tailscaled-autoconnect` unit (via
# `services.tailscale.authKeyFile`). It watches the backend state and only
# runs `tailscale up --auth-key` when the node actually needs authentication,
# so it is safe on a node that is already logged in. The key is read from the
# agenix runtime path at start-up and never enters the Nix store.
#
# Usage:
#   # Default: join with the agenix-encrypted auth key
#   my.features.network.vpn.tailscale.enable = true;
#
#   # Also accept subnet routes advertised by other nodes
#   my.features.network.vpn.tailscale.acceptRoutes = true;
#
#   # Tailscale SSH (on by default through modules/policy/tailnet.nix)
#   my.features.network.vpn.tailscale.ssh = true;
#
#   # No automatic login (authenticate by hand with `tailscale up`)
#   my.features.network.vpn.tailscale = {
#     enable = true;
#     auth.mode = "manual";
#   };
#
#   # Bootstrap with a key that is not in agenix yet
#   my.features.network.vpn.tailscale = {
#     enable = true;
#     auth = {
#       mode = "bootstrap";
#       bootstrapKey = "/path/to/key";
#     };
#   };
# ============================================================================
{ config, lib, ... }:
let
  cfg = config.my.features.network.vpn.tailscale;

  authKeyPath =
    if cfg.auth.mode == "agenix" then
      config.age.secrets.tailscale-authkey.path
    else if cfg.auth.mode == "bootstrap" then
      cfg.auth.bootstrapKey
    else
      null;

  # `tailscale up` refuses to change settings on a configured node unless every
  # non-default flag is repeated, so the same flags go to `up` and `set`.
  flags = lib.optional cfg.acceptRoutes "--accept-routes" ++ lib.optional cfg.ssh "--ssh";
in
{
  options.my.features.network.vpn.tailscale = {
    enable = lib.mkEnableOption "Tailscale VPN";

    acceptRoutes = lib.mkOption {
      type = lib.types.bool;
      default = false;
      description = "Accept subnet routes advertised by other nodes on the tailnet.";
    };

    ssh = lib.mkOption {
      type = lib.types.bool;
      default = false;
      description = ''
        Run Tailscale SSH: tailscaled answers port 22 on this node's tailnet
        address and authenticates by tailnet identity, as allowed by the
        `ssh` rules of the tailnet policy (no SSH keys needed). OpenSSH keeps
        serving every other interface.
      '';
    };

    auth = {
      mode = lib.mkOption {
        type = lib.types.enum [
          "agenix"
          "bootstrap"
          "manual"
        ];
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
    assertions = [
      {
        assertion = cfg.auth.mode != "bootstrap" || cfg.auth.bootstrapKey != null;
        message = "my.features.network.vpn.tailscale.auth.bootstrapKey must be set when auth.mode = \"bootstrap\".";
      }
    ];

    services.tailscale = {
      enable = true;
      authKeyFile = authKeyPath;
      extraUpFlags = flags;
      extraSetFlags = flags;
    };

    # `tailscale up` blocks until the control server is reachable, so wait for
    # the network and retry instead of failing once at boot.
    systemd.services.tailscaled-autoconnect = lib.mkIf (authKeyPath != null) {
      after = [ "network-online.target" ];
      wants = [ "network-online.target" ];
      startLimitBurst = 5;
      startLimitIntervalSec = 300;
      serviceConfig = {
        Restart = "on-failure";
        RestartSec = 10;
      };
    };
  };
}
