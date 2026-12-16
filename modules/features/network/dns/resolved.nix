# ============================================================================
# DNS Feature (systemd-resolved)
# ============================================================================
# systemd-resolved with explicit upstream resolvers. Tailscale's MagicDNS
# registers itself with resolved per-link, so tailnet names keep working.
# ============================================================================
{ config, lib, ... }:
let
  cfg = config.my.features.network.dns;
in
{
  options.my.features.network.dns = {
    enable = lib.mkEnableOption "systemd-resolved DNS";

    servers = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      default = [
        "1.1.1.1"
        "8.8.8.8"
      ];
      description = "Upstream DNS servers.";
    };
  };

  config = lib.mkIf cfg.enable {
    services.resolved.enable = true;
    networking.nameservers = cfg.servers;
  };
}
