# ============================================================================
# Zellij Feature
# ============================================================================
# Zellij terminal multiplexer, set up for long-lived sessions that are
# attached from other devices: start work on one machine, `ssh <host>` from
# anywhere on the tailnet (Tailscale SSH) and pick it up again.
#
# The config is installed system-wide as /etc/zellij/config.kdl, which zellij
# reads when the user has no ~/.config/zellij/config.kdl of their own (a user
# file replaces it entirely rather than merging).
#
# Sessions survive dropped connections and closed terminals (they detach), and
# are serialized to disk so a session that died with a reboot can be
# resurrected with `zellij attach <name>`.
#
# Daily use:
#   za                  attach to the `main` session, creating it if needed
#   zellij attach <s>   attach to (or resurrect) session <s>
#   zl                  list running and resurrectable sessions
#   Ctrl+o d            detach, leaving the session running
#
# Copying uses OSC 52, so selected text lands in the clipboard of whichever
# terminal is attached, including over SSH.
# ============================================================================
{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.my.features.shell.zellij;
in
{
  options.my.features.shell.zellij = {
    enable = lib.mkEnableOption "Zellij terminal multiplexer";

    theme = lib.mkOption {
      type = lib.types.str;
      default = "catppuccin-mocha";
      description = "Built-in zellij theme (see `zellij setup --dump-config`).";
    };
  };

  config = lib.mkIf cfg.enable {
    environment.systemPackages = [ pkgs.zellij ];

    environment.etc."zellij/config.kdl".text = ''
      // Managed by NixOS (firn: modules/features/shell/zellij.nix).
      // A ~/.config/zellij/config.kdl replaces this file entirely.

      // Keep sessions alive when the terminal or SSH connection goes away,
      // and persist them so they can be resurrected after a reboot.
      on_force_close "detach"
      session_serialization true
      serialize_pane_viewport true
      scrollback_lines_to_serialize 10000

      theme "${cfg.theme}"
      show_startup_tips false
      show_release_notes false

      mouse_mode true
      copy_on_select true
      scroll_buffer_size 50000
    '';

    environment.shellAliases = {
      za = "zellij attach --create main";
      zl = "zellij list-sessions";
    };
  };
}
