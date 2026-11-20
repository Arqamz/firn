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

  # Power (UPower + tuned — also powers Noctalia's battery/power-profile widgets)
  my.features.power.enable = true;

  # Network
  my.features.network = {
    dns.enable = true;
    manager.enable = true;
    firewall.enable = true;
    wifi.home.enable = true;
  };

  # Manually set firewall override
  networking.firewall.trustedInterfaces = [ "virbr-cluster" ];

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

  # OpenLogi: nixpkgs' programs.openlogi module installs the package and its udev
  # rules (uaccess on hidraw/uinput); the package comes from the upstream flake.
  programs.openlogi = {
    enable = true;
    # Upstream only adds the graphics RUNPATH (wayland/vulkan/GL) to
    # openlogi-desktop. The Actions Ring helper, openlogi-overlay, is also GPUI
    # and dlopen()s libwayland-client at runtime, so it panics with
    # `NoWaylandLib` on startup and the ring never appears. Patch it here.
    package =
      let
        orig = inputs.openlogi.packages.${pkgs.stdenv.hostPlatform.system}.openlogi;
      in
      pkgs.runCommand "openlogi-${orig.version}-overlayfix"
        {
          nativeBuildInputs = [ pkgs.patchelf ];
          inherit (orig) version meta;
        }
        ''
          cp -r ${orig} $out
          chmod -R u+w $out
          patchelf --add-rpath ${pkgs.lib.makeLibraryPath [ pkgs.libGL pkgs.wayland pkgs.vulkan-loader ]} $out/bin/openlogi-overlay
          substituteInPlace $out/share/systemd/user/openlogi-agent.service \
            --replace-quiet ${orig} $out
        '';
  };

  # nixpkgs' module has no launchAtLogin/user service, so link the package's own
  # openlogi-agent unit and start it with the graphical session.
  systemd.packages = [ config.programs.openlogi.package ];
  systemd.user.services.openlogi-agent.wantedBy = [ "graphical-session.target" ];

  # Provide a dynamic linker so pip-installed CUDA wheels (PyTorch cu12x for
  # Blackwell sm_120, CuPy, etc.) run unpatched inside dev-shell venvs.
  programs.nix-ld.enable = true;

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
