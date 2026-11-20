# ============================================================================
# Docker Virtualisation Feature
# ============================================================================
# Docker engine with optional NVIDIA GPU passthrough via the CDI-based
# nvidia-container-toolkit. Enable `nvidia` only on hosts that also set
# my.hardware.nvidia.enable.
#
# nixpkgs only registers the `nvidia` docker runtime (needed for
# `docker run --gpus all`) and writes /etc/nvidia-container-runtime/config.toml
# under the DEPRECATED `virtualisation.docker.enableNvidia`; the replacement,
# `hardware.nvidia-container-toolkit.enable`, enables CDI only
# (`--device nvidia.com/gpu=all`). So the runtime registration and config.toml
# below deliberately mirror what the deprecated option generates (compare with
# nixos/modules/services/hardware/nvidia-container-toolkit/default.nix when
# bumping nixpkgs).
# ============================================================================
{
  config,
  lib,
  pkgs,
  ...
}:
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

    # CDI-based GPU support: `docker run --device nvidia.com/gpu=all ...`.
    # `--gpus all` additionally needs the nvidia runtime registered below.
    hardware.nvidia-container-toolkit.enable = lib.mkIf cfg.nvidia true;

    virtualisation.docker.daemon.settings = lib.mkIf cfg.nvidia {
      default-runtime = "nvidia";
      runtimes.nvidia.path = lib.getExe' (lib.getOutput "tools" config.hardware.nvidia-container-toolkit.package) "nvidia-container-runtime";
    };

    # The runtime shells out to the toolkit's tools, so docker needs them on PATH.
    virtualisation.docker.extraPackages = lib.mkIf cfg.nvidia [
      (lib.getOutput "tools" config.hardware.nvidia-container-toolkit.package)
    ];

    environment.etc."nvidia-container-runtime/config.toml" = lib.mkIf cfg.nvidia {
      text = ''
        accept-nvidia-visible-devices-as-volume-mounts = true
        disable-require = true
        supported-driver-capabilities = "compat32,compute,display,graphics,ngx,utility,video"
        [nvidia-container-cli]
        environment = []
        ldconfig = "@${lib.getExe' pkgs.glibc "ldconfig"}"
        load-kmods = true
        no-cgroups = false
        path = "${lib.getExe' pkgs.libnvidia-container "nvidia-container-cli"}"
        [nvidia-container-runtime]
        mode = "cdi"
        runtimes = ["docker-runc", "runc", "crun"]
        [nvidia-container-runtime-hook]
        path = "${lib.getOutput "tools" config.hardware.nvidia-container-toolkit.package}/bin/nvidia-container-runtime-hook"
        skip-mode-detection = false
        [nvidia-ctk]
        path = "${lib.getExe' config.hardware.nvidia-container-toolkit.package "nvidia-ctk"}"
      '';
    };

    # Client tooling for working with containers and local k8s.
    environment.systemPackages = with pkgs; [
      docker-compose # multi-container orchestration via compose files
      lazydocker # terminal UI for managing docker containers/images
    ];
  };
}
