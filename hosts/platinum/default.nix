{ config, pkgs, inputs, ... }:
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
  
  # Graphical
  my.features.graphical.desktop.niri.enable = true;
  
  # Audio
  my.features.audio.pipewire.enable = true;
  
  # Network
  my.features.network = {
    dns.enable = true;
    manager.enable = true;
    firewall.enable = true;
    wifi.home.enable = true;
  };

  # DNS servers must be set manually since the feature doesn't assume them
  networking.nameservers = [ "1.1.1.1" "8.8.8.8" ];
  
  # Security
  # Enables GNUPG agent, OpenSSH server, and sudo settings
  my.features.security.enable = true;
  
  # System (boot/locale)
  my.features.system.enable = true;

  # ============================================================================
  # Hardware
  # ============================================================================
  my.hardware.nvidia.enable = true;
  my.hardware.bluetooth.enable = true;

  # ============================================================================
  # Virtualisation
  # ============================================================================
  # Docker with NVIDIA GPU passthrough for containerised GPU workloads
  # (NGC images, GPU-accelerated HPL, k8s device-plugin experiments).
  my.features.virtualisation.docker = {
    enable = true;
    nvidia = true;
  };

  # Android container for sideloading/running mobile apps under niri (Wayland).
  # First-time setup (waydroid init, ARM translation, app install) is manual
  # - see chat/PR notes for the exact commands.
  my.features.virtualisation.waydroid.enable = true;

  # ============================================================================
  # User Configuration
  # ============================================================================

  # ClaudeCode overlay from flake input
  nixpkgs.overlays = [ inputs.claude-code.overlays.default ];

  users.users.arqam = {
    isNormalUser = true;
    extraGroups = [ "wheel" "libvirtd" "kvm" "docker" ];
    packages = with pkgs; [
      # Flake inputs
      inputs.noctalia.packages.${pkgs.stdenv.hostPlatform.system}.default
      libnotify # notify-send, used by Claude Code hooks (Noctalia is the notification daemon)
      #inputs.opencode.packages.${pkgs.stdenv.hostPlatform.system}.default
      inputs.antigravity-nix.packages.${pkgs.stdenv.hostPlatform.system}.default

      # ClaudeCode
      claude-code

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
    openssh.authorizedKeys.keys = [ 
      config.my.constants.ssh-keys.arqam
    ];
  };
}
