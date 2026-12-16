# ============================================================================
# Nickel - Graphical Test VM
# ============================================================================
# A QEMU guest used to try desktop environments and new features before they
# reach real hardware. Several desktops are enabled side by side.
# ============================================================================
{ config, pkgs, ... }:
{
  imports = [
    # Include the results of the hardware scan (file systems, kernel modules, etc.)
    ./hardware-configuration.nix
  ];

  # ============================================================================
  # Bootloader Configuration
  # ============================================================================
  boot.loader.systemd-boot.enable = true;
  boot.kernelPackages = pkgs.linuxPackages_latest;

  # ============================================================================
  # System Identity & Locale
  # ============================================================================
  time.timeZone = "Asia/Karachi";

  # ============================================================================
  # Features
  # ============================================================================
  # Security
  my.features.security.enable = true;

  # Networking
  my.features.network.manager.enable = true;

  # ============================================================================
  # Hardware
  # ============================================================================
  # VM/QEMU hardware
  services.qemuGuest.enable = true;

  # ============================================================================
  # Desktop Environments / Window Managers
  # ============================================================================
  # You can enable multiple environments simultaneously.
  my.features.graphical.desktop = {
    gnome.enable = true;
    kde.enable = true;
    niri.enable = true;
    xfce.enable = true;
  };

  # Disable graphical ask password to avoid conflicting values set when both Plasma and Gnome are enabled
  programs.ssh.enableAskPassword = false;

  # ============================================================================
  # Display Manager
  # ============================================================================
  # Select ONE display manager to manage login sessions:
  #   gdm (best for GNOME), sddm (best for KDE), lightdm (best for XFCE).
  # niri also brings greetd; SDDM wins here.
  my.features.graphical.displaymanager.sddm.enable = true;

  # Several desktops are enabled and Plasma and niri each claim to be the default
  # session, which is a module conflict. Pick one; the others stay selectable
  # from the login screen.
  services.displayManager.defaultSession = "plasma";

  # ============================================================================
  # User Configuration
  # ============================================================================
  users.users.${config.my.user.name}.extraGroups = [
    "video"
    "audio"
  ];
}
