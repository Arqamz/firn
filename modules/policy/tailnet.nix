# ============================================================================
# Tailnet Policy
# ============================================================================
# Every host joins the Tailscale network and accepts Tailscale SSH, so any
# device on the tailnet can `ssh <host>` (and attach to its zellij sessions)
# without distributing SSH keys. Who may log in as whom is decided by the
# `ssh` rules in the tailnet policy file (Tailscale admin console).
# ============================================================================
{ config, lib, ... }:
let
  cfg = config.my.policy.tailnet;
in
{
  options.my.policy.tailnet = {
    enable = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Join the Tailscale mesh network by default";
    };
  };

  config = lib.mkIf cfg.enable {
    my.features.network.vpn.tailscale = {
      enable = true;
      ssh = lib.mkDefault true;
    };
  };
}
