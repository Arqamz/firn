# ============================================================================
# Zinc - WSL2 Instance
# ============================================================================
# Headless NixOS-WSL environment for development work on Windows.
# https://github.com/nix-community/NixOS-WSL
# ============================================================================
{
  config,
  pkgs,
  inputs,
  ...
}:
{
  imports = [
    inputs.nixos-wsl.nixosModules.default
  ];

  # ============================================================================
  # WSL-Specific Configuration
  # ============================================================================
  wsl.enable = true;
  wsl.defaultUser = config.my.user.name;

  # The VSCode Remote server requires /lib64/ld-linux-x86-64.so.2
  # Nix-ld provides the missing loader
  programs.nix-ld.enable = true;

  # ============================================================================
  # Features
  # ============================================================================

  # Security - GnuPG agent, OpenSSH server and sudo settings
  my.features.security.enable = true;

  # ============================================================================
  # User Configuration
  # ============================================================================
  users.users.${config.my.user.name}.packages = with pkgs; [
    texliveTeTeX
  ];
}
