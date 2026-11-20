# Nebius AI Cloud CLI - not packaged in nixpkgs, so fetch the pinned static
# binary release directly. Bump `version`/`hash` together when updating
# (https://storage.eu-north1.nebius.cloud/cli/release/stable).
{
  lib,
  stdenvNoCC,
  fetchurl,
}:
stdenvNoCC.mkDerivation rec {
  pname = "nebius-cli";
  version = "0.12.267";

  src = fetchurl {
    url = "https://storage.eu-north1.nebius.cloud/cli/release/${version}/linux/x86_64/nebius";
    hash = "sha256-Bld2WuCwo1BXdKUmO3fYGiqs6QWw/+/Ln7LqXMN3OaE=";
  };

  dontUnpack = true;
  dontBuild = true;

  installPhase = ''
    runHook preInstall
    install -Dm755 $src $out/bin/nebius
    runHook postInstall
  '';

  meta = {
    description = "Nebius AI Cloud CLI";
    homepage = "https://nebius.com";
    mainProgram = "nebius";
    platforms = [ "x86_64-linux" ];
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
  };
}
