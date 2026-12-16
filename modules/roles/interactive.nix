# ============================================================================
# Interactive Role
# ============================================================================
# A human actively uses this system. This role is appropriate for:
#   - Desktops, laptops, and workstations
#   - WSL/Darwin instances
#   - SSH-accessed development machines
#
# This role provides:
#   - Shell configuration (zsh default with powerlevel10k)
#   - Zellij terminal multiplexer for persistent, re-attachable sessions
#   - CLI tools (ripgrep, fd, jq, yazi, eza, etc.)
#   - Terminal fonts
#   - TUI utilities
#   - Agenix CLI for managing encrypted secrets
#
# It does NOT assume graphical capabilities, audio, or hardware features.
# ============================================================================
{
  config,
  lib,
  pkgs,
  packageSets,
  ...
}:
let
  cfg = config.my.roles.interactive;
in
{
  options.my.roles.interactive.enable = lib.mkEnableOption "Interactive Role";

  config = lib.mkIf cfg.enable {

    # Enable ZSH shell feature
    my.features.shell.zsh.enable = lib.mkDefault true;
    my.features.shell.zellij.enable = lib.mkDefault true;

    # Package composition from constants
    environment.systemPackages =
      packageSets.core ++ packageSets.nix ++ packageSets.inspect ++ packageSets.net ++ packageSets.ux;

    # Font configuration for terminals
    fonts.packages = with pkgs; [
      meslo-lgs-nf # Powerlevel10k's recommended font
      nerd-fonts.jetbrains-mono
      noto-fonts
      noto-fonts-cjk-sans
      noto-fonts-color-emoji
    ];

  };
}
