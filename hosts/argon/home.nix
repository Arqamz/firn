# ============================================================================
# Argon - Android/Termux (proot)
# ============================================================================
# A Debian userland running under proot, launched via Termux's proot-distro
# on an Android device. There is no systemd and no real root here, so this
# host cannot be a NixOS system (nixosConfigurations/mkSystem) no matter what
# - `system.build.toplevel` activation needs systemd to switch to. This is a
# standalone home-manager profile for the `arqam` Linux user instead, which
# only needs write access to /nix and doesn't need to activate any services.
#
# Apply with (from inside the container, logged in as arqam):
#   nix run home-manager -- switch --flake .#arqam@argon
# ============================================================================
{
  config,
  lib,
  pkgs,
  inputs,
  packageSets,
  ...
}:
{
  imports = [
    # Reuse the same package-set definitions the NixOS hosts use - pure data,
    # no NixOS-specific options, so it's safe to import outside mkSystem.
    ../../modules/constants/packages.nix
  ];

  home.username = "arqam";
  home.homeDirectory = "/home/arqam";
  home.stateVersion = "25.11";

  # Required for home-manager to activate on a non-NixOS system
  targets.genericLinux.enable = true;

  programs.home-manager.enable = true;

  # Mirrors the "interactive" role's package set on the NixOS hosts, minus
  # net/inspect (hardware/network inspection tools that don't apply in a
  # userland proot container).
  home.packages = packageSets.core ++ packageSets.nix ++ packageSets.ux;

  home.sessionVariables = {
    EDITOR = "vim";

    # proot-distro's `login` only exports $SHELL when given an explicit
    # `-- command` override, not for a plain default-shell login - so tools
    # that read $SHELL directly (e.g. microfetch) see it empty otherwise.
    SHELL = "${pkgs.zsh}/bin/zsh";
  };

  programs.zsh = {
    enable = true;
    enableCompletion = true;
    autosuggestion.enable = true;
    syntaxHighlighting.enable = true;

    history = {
      size = 10000;
      path = "${config.home.homeDirectory}/.zsh_history";
    };

    oh-my-zsh = {
      enable = true;
      plugins = [
        "git"
        "z"
        "sudo"
        "extract"
      ];
    };

    shellAliases = {
      nshell = "nix-shell --run $SHELL";
      ndevelop = "nix develop --command $SHELL";
    };

    # Same Powerlevel10k setup as modules/features/shell/zsh.nix, adapted to
    # source from $HOME instead of /etc since we have no root to write there.
    initContent = ''
      if [[ -r "''${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-''${(%):-%n}.zsh" ]]; then
        source "''${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-''${(%):-%n}.zsh"
      fi

      source ${pkgs.zsh-powerlevel10k}/share/zsh-powerlevel10k/powerlevel10k.zsh-theme
      [[ -f "$HOME/.p10k.zsh" ]] && source "$HOME/.p10k.zsh"
    '';
  };

  home.file.".p10k.zsh".source = inputs.dotfiles.files.zsh.p10k;
}
