# ============================================================================
# Docker Virtualisation Feature
# ============================================================================
# Docker engine with optional NVIDIA GPU passthrough via the CDI-based
# nvidia-container-toolkit (the modern replacement for the removed
# virtualisation.docker.enableNvidia option). Enable `nvidia` only on hosts
# that also set my.hardware.nvidia.enable.
# ============================================================================
{ config, lib, pkgs, ... }:
let
  cfg = config.my.features.virtualisation.docker;
in
{
  options.my.features.virtualisation.docker = {
    enable = lib.mkEnableOption "Docker Virtualisation";
    nvidia = lib.mkEnableOption "NVIDIA GPU support for Docker containers";
  };

  config = lib.mkIf cfg.enable {
    virtualisation.docker.enable = true;

    # Modern NixOS GPU container integration (replaces enableNvidia).
    # Exposes the GPU to `docker run --gpus all ...` via CDI.
    hardware.nvidia-container-toolkit.enable = lib.mkIf cfg.nvidia true;

    virtualisation.docker.daemon.settings = lib.mkIf cfg.nvidia {
      default-runtime = "nvidia";
      runtimes.nvidia.path = lib.getExe'
        (lib.getOutput "tools" config.hardware.nvidia-container-toolkit.package)
        "nvidia-container-runtime";
    };

    environment.etc."nvidia-container-runtime/config.toml" = lib.mkIf cfg.nvidia {
      text = ''
        accept-nvidia-visible-devices-as-volume-mounts = true
        disable-require = true
        [nvidia-container-cli]
        ldconfig = "@${lib.getExe' pkgs.glibc "ldconfig"}"
        load-kmods = true
        no-cgroups = false
        path = "${lib.getExe' pkgs.libnvidia-container "nvidia-container-cli"}"
        [nvidia-container-runtime]
        mode = "cdi"
        runtimes = ["docker-runc", "runc", "crun"]
        [nvidia-container-runtime-hook]
        path = "${lib.getOutput "tools" config.hardware.nvidia-container-toolkit.package}/bin/nvidia-container-runtime-hook"
        [nvidia-ctk]
        path = "${lib.getExe' config.hardware.nvidia-container-toolkit.package "nvidia-ctk"}"
      '';
    };

    # Client tooling for working with containers and local k8s.
    environment.systemPackages = with pkgs; [
      docker-compose  # multi-container orchestration via compose files
      lazydocker      # terminal UI for managing docker containers/images
    ];
  };
}
