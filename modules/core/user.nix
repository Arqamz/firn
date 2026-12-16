# ============================================================================
# Primary User
# ============================================================================
# The one human account every host has. Group membership follows the features
# that are actually enabled (NetworkManager, libvirtd, docker), so hosts only
# list what is genuinely host-specific: packages and unusual groups.
#
# Usage in a host:
#   users.users.${config.my.user.name}.packages = [ ... ];
#   users.users.${config.my.user.name}.extraGroups = [ "video" ];
# ============================================================================
{ config, lib, ... }:
let
  cfg = config.my.user;
in
{
  options.my.user = {
    enable = lib.mkEnableOption "the primary user account" // {
      default = true;
    };

    name = lib.mkOption {
      type = lib.types.str;
      default = "arqam";
      description = "Login name of the primary user.";
    };

    authorizedKeys = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      default = [ config.my.constants.ssh-keys.arqam ];
      description = "SSH public keys allowed to log in as the primary user.";
    };
  };

  config = lib.mkIf cfg.enable {
    users.users.${cfg.name} = {
      isNormalUser = true;
      description = cfg.name;
      extraGroups = [
        "wheel"
      ]
      ++ lib.optional config.networking.networkmanager.enable "networkmanager"
      ++ lib.optionals config.virtualisation.libvirtd.enable [
        "libvirtd"
        "kvm"
      ]
      ++ lib.optional config.virtualisation.docker.enable "docker";
      openssh.authorizedKeys.keys = cfg.authorizedKeys;
    };
  };
}
