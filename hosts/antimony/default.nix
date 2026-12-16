# ============================================================================
# Antimony - Laptop Workstation
# ============================================================================
# Laptop running Hyprland compositor with noctalia shell.
# Configured for lightweight mobile usage and overflow workloads.
#
# Hardware:
#   - Intel i7-8550U CPU with UHD 620 iGPU and a 940MX dGPU
#   - Btrfs filesystem with subvolumes (@root, @nix, @persist)
# ============================================================================
{
  config,
  lib,
  pkgs,
  inputs,
  ...
}:
{
  imports = [
    # Include the results of the hardware scan (file systems, kernel modules, etc.)
    ./hardware-configuration.nix
  ];

  # ============================================================================
  # Bootloader Configuration
  # ============================================================================
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;
  boot.kernelPackages = pkgs.linuxPackages_latest;

  # ============================================================================
  # System Identity & Locale
  # ============================================================================
  time.timeZone = "Asia/Karachi";

  # ============================================================================
  # Features
  # ============================================================================

  # Graphical - Hyprland compositor
  my.features.graphical.desktop.hyprland.enable = true;

  # Audio
  my.features.audio.pipewire.enable = true;

  # Network
  my.features.network = {
    dns.enable = true;
    manager.enable = true;
    firewall.enable = true;
    wifi.home.enable = true;
  };

  # Security - GnuPG agent, OpenSSH server and sudo settings
  my.features.security.enable = true;

  # Remote deployment logs in as root over OpenSSH, with the same key as the
  # user (password logins are disabled fleet-wide).
  services.openssh.settings.PermitRootLogin = lib.mkForce "prohibit-password";
  users.users.root.openssh.authorizedKeys.keys = config.my.user.authorizedKeys;

  # System (boot/locale)
  my.features.system.enable = true;

  # ============================================================================
  # Memory Management
  # ============================================================================
  # Compressed swap in RAM
  zramSwap = {
    enable = true;
    algorithm = "zstd";
  };

  # ============================================================================
  # Services
  # ============================================================================

  # Auto-login on tty1
  services.getty.autologinUser = config.my.user.name;

  # ============================================================================
  # User Configuration
  # ============================================================================
  users.users.${config.my.user.name}.packages = with pkgs; [
    # Flake inputs
    inputs.noctalia.packages.${pkgs.stdenv.hostPlatform.system}.default
    libnotify # notify-send, used by Claude Code hooks (Noctalia is the notification daemon)
    inputs.antigravity-nix.packages.${pkgs.stdenv.hostPlatform.system}.default

    # CLI
    license-cli

    # GUI Applications
    spotify-tray
    vscode
    spotify
    google-chrome
    whatsapp-electron
    vesktop
    obs-studio
    mpv
    nemo
  ];
}
