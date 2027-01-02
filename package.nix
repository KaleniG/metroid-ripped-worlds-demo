{ lib
, stdenv
, makeWrapper
, makeDesktopItem
, copyDesktopItems
, winePackages
  # Not called "wine", or callPackage would fill in the stable 11.0.
, winePackage ? (if lib.versionAtLeast winePackages.stable.version "11.21" then winePackages.stable else winePackages.unstable)
, coreutils
, findutils
, gnugrep
, gnused
, libx11
, libxrandr
, libnotify
, p7zip
, util-linux
, xdotool
, xwayland
, zenity
, fluidsynth
, soundfont-generaluser-gs
  # Where the game is kept, e.g. "$HOME/Games/MetroidRippedWorldsDemo".
  # null: ~/.local/share/metroid-ripped-worlds-demo
, gameFolder ? null
}:

let
  wrapperArgs = [
    "--set" "METROIDRIPPEDWORLDSDEMO_PACKAGED" "1"
    "--prefix" "PATH" ":" (lib.makeBinPath [
      winePackage coreutils findutils gnugrep gnused libnotify p7zip util-linux xdotool xwayland zenity fluidsynth
    ])
  ] ++ lib.optionals (gameFolder != null) [
    # Double quotes, so that $HOME in it works.
    "--run" ''export METROIDRIPPEDWORLDSDEMO_DIR="''${METROIDRIPPEDWORLDSDEMO_DIR:-${gameFolder}}"''
  ];
in
stdenv.mkDerivation {
  pname = "metroid-ripped-worlds-demo";
  version = "1.0.0";

  src = lib.fileset.toSource {
    root = ./.;
    fileset = lib.fileset.unions [ ./metroid-ripped-worlds-demo ./icon.png ./bars.c ./frame.c ./cover.c ];
  };

  nativeBuildInputs = [ makeWrapper copyDesktopItems ];
  buildInputs = [ libx11 libxrandr ];
  dontConfigure = true;
  buildPhase = ''
    runHook preBuild
    $CC -O2 -Wall -Wextra -o bars bars.c -lX11
    $CC -O2 -Wall -Wextra -shared -fPIC -o frame.so frame.c -ldl
    $CC -O2 -Wall -Wextra -o cover cover.c -lX11 -lXrandr
    runHook postBuild
  '';

  desktopItems = [
    (makeDesktopItem {
      name = "metroid-ripped-worlds-demo";
      desktopName = "Metroid: Ripped Worlds (first version)";
      comment = "The first version of the small fan game";
      exec = "metroid-ripped-worlds-demo choose";
      icon = "metroid-ripped-worlds-demo";
      categories = [ "Game" ];
      startupWMClass = "metroid ripped worlds.exe";
      actions.full = { name = "Play in Full Screen"; exec = "metroid-ripped-worlds-demo play"; };
      actions.window = { name = "Play in a Small Window"; exec = "metroid-ripped-worlds-demo window"; };
    })
  ];

  installPhase = ''
    runHook preInstall
    install -Dm755 metroid-ripped-worlds-demo $out/bin/metroid-ripped-worlds-demo
    install -Dm644 icon.png $out/share/icons/hicolor/256x256/apps/metroid-ripped-worlds-demo.png
    install -Dm755 bars $out/libexec/metroid-ripped-worlds-demo/bars
    install -Dm755 frame.so $out/libexec/metroid-ripped-worlds-demo/frame.so
    install -Dm755 cover $out/libexec/metroid-ripped-worlds-demo/cover
    runHook postInstall
  '';

  postFixup = ''
    wrapProgram $out/bin/metroid-ripped-worlds-demo ${lib.escapeShellArgs wrapperArgs} --set METROIDRIPPEDWORLDSDEMO_BARS $out/libexec/metroid-ripped-worlds-demo/bars --set METROIDRIPPEDWORLDSDEMO_FRAME $out/libexec/metroid-ripped-worlds-demo/frame.so --set METROIDRIPPEDWORLDSDEMO_COVER $out/libexec/metroid-ripped-worlds-demo/cover --set METROIDRIPPEDWORLDSDEMO_SOUNDFONT ${soundfont-generaluser-gs}/share/soundfonts/GeneralUser-GS.sf2
  '';

  meta = {
    description = "Setup and launcher for Metroid: Ripped Worlds (first version) (2005) with Wine; the game itself is not included";
    homepage = "https://github.com/KaleniG/metroid-ripped-worlds-demo";
    license = lib.licenses.mit;
    mainProgram = "metroid-ripped-worlds-demo";
    platforms = [ "x86_64-linux" ];
  };
}
