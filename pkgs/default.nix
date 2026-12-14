# ============================================================================
# Local package overlay
# ============================================================================
# Packages that are not in nixpkgs, or that need local fixes, one file each.
# Applied to every host by `lib.mkSystem` and exposed as `overlays.default`
# (and the packages as `packages.<system>.*`) from the flake.
#
# Add a package by dropping `<name>.nix` here and listing it below.
# ============================================================================
{ inputs }:
final: _prev: {
  # Not packaged in nixpkgs: the pinned static release binary.
  nebius-cli = final.callPackage ./nebius-cli.nix { };

  # Not packaged in nixpkgs: the pinned official AppImage.
  grok-bot = final.callPackage ./grok-bot.nix { };

  # nixpkgs-unstable lags upstream (1.169.0 vs 2.7.0). Drop this override once
  # nixpkgs catches up.
  doctl = _prev.doctl.overrideAttrs (_: rec {
    version = "2.7.0";
    src = final.fetchFromGitHub {
      owner = "digitalocean";
      repo = "doctl";
      tag = "v${version}";
      hash = "sha256-LCxYt+0uysJiTJ3rHSINrjcAu0QLNrSA6jsWLwLrrzM=";
    };
  });

  # Deliberately shadows nixpkgs' `openlogi`: the upstream flake tracks far
  # ahead of nixpkgs (the Actions Ring and MX Master 4 haptics need it) and
  # needs the fixes in openlogi.nix. `programs.openlogi` picks this up because
  # its `package` defaults to `pkgs.openlogi`.
  openlogi = final.callPackage ./openlogi.nix { inherit inputs; };
}
