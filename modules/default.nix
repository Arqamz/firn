# ============================================================================
# Module Tree Root
# ============================================================================
# The single entry point for every custom NixOS module, imported by
# `lib.mkSystem` for every host. Every `.nix` file below this directory is
# imported recursively, so adding a module is just dropping a file in the right
# place - there are no per-directory index files to keep in sync.
#
# Layout:
#   core/       Settings every NixOS system needs (nix settings, the user)
#   constants/  Public, reusable data (SSH keys, package sets)
#   policy/     Opinionated defaults that hosts may opt out of (unfree,
#               tailnet, GC, sudo)
#   features/   Narrow, opt-in capabilities (`my.features.*`, `my.hardware.*`):
#               graphical, audio, shell, network, security, virtualisation...
#               Features never assume a role.
#   roles/      Machine intent (`my.roles.*`), composing features with
#               `mkDefault` so hosts can still override them:
#                 interactive  a human uses it (shell, CLI/TUI tools, fonts)
#                 mobile       battery powered (power management, backlight)
#                 compute      performance / VM host (libvirtd)
#                 server       service-first, headless
#               Roles are orthogonal: desktop = interactive + compute,
#               laptop = interactive + mobile. The role list is derived from the
#               file names in roles/ (see lib/default.nix).
#
# Every option lives under `my.` and every module follows the same shape:
#   options.my.<path>.enable = lib.mkEnableOption "...";
#   config = lib.mkIf cfg.enable { ... };
# ============================================================================
{ lib, ... }:
{
  imports = lib.recursivelyImport {
    list = [ ./. ];
    exclude = [ ./default.nix ];
  };
}
