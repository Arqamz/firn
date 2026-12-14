# Grok Bot - xAI's desktop agent (Electron). Not packaged in nixpkgs, so wrap
# the pinned official AppImage. The download URL embeds a build commit; get the
# current one by following the redirect from
# https://api2.cursor.sh/updates/download/stable/linux-x64/grok-bot-6f47c900083d6a0c
# (linked from https://grok.com/bot/download), then bump `version`, `commit`
# and `hash` together.
{
  lib,
  appimageTools,
  fetchurl,
}:
let
  pname = "grok-bot";
  version = "1.11.2";
  commit = "fbd6f860e21a4bbff413c1768682f7b80d35cee2";

  src = fetchurl {
    url = "https://downloads.cursor.com/grokbot/stable/${commit}/linux/x64/Grok_Bot_${version}.AppImage";
    hash = "sha256-mfpztEKzt8fyZ/c3oZdzkjkRUBcC7vex10jP/68lDV8=";
  };

  contents = appimageTools.extract { inherit pname version src; };
in
appimageTools.wrapType2 {
  inherit pname version src;

  extraInstallCommands = ''
    install -Dm444 ${contents}/grok-bot.desktop $out/share/applications/grok-bot.desktop
    substituteInPlace $out/share/applications/grok-bot.desktop \
      --replace-fail 'Exec=AppRun --no-sandbox -- %U' 'Exec=grok-bot %U'
    cp -r ${contents}/usr/share/icons $out/share/icons
  '';

  meta = {
    description = "xAI's Grok Bot desktop agent";
    homepage = "https://grok.com/product/bot";
    downloadPage = "https://grok.com/bot/download";
    license = lib.licenses.unfree;
    mainProgram = "grok-bot";
    platforms = [ "x86_64-linux" ];
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
  };
}
