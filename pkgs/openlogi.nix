# OpenLogi from the upstream flake, with two local fixes.
{
  inputs,
  lib,
  stdenv,
  runCommand,
  patchelf,
  zstd,
  libGL,
  wayland,
  vulkan-loader,
}:
let
  upstream = inputs.openlogi.packages.${stdenv.hostPlatform.system}.openlogi.overrideAttrs (old: {
    # zstd-sys asks for the system libzstd, which upstream does not list.
    buildInputs = (old.buildInputs or [ ]) ++ [ zstd ];
  });
in
# Upstream only adds the graphics RUNPATH (wayland/vulkan/GL) to
# openlogi-desktop. The Actions Ring helper, openlogi-overlay, is also GPUI and
# dlopen()s libwayland-client at runtime, so it panics with `NoWaylandLib` on
# startup and the ring never appears. Patch it here.
runCommand "openlogi-${upstream.version}-overlayfix"
  {
    nativeBuildInputs = [ patchelf ];
    inherit (upstream) version meta;
  }
  ''
    cp -r ${upstream} $out
    chmod -R u+w $out
    patchelf --add-rpath ${
      lib.makeLibraryPath [
        libGL
        wayland
        vulkan-loader
      ]
    } $out/bin/openlogi-overlay
    substituteInPlace $out/share/systemd/user/openlogi-agent.service \
      --replace-quiet ${upstream} $out
  ''
