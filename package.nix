{
  stdenv,
  fetchurl,
  unzip,
  makeDesktopItem,
  buildFHSEnv,
  mono,
  sdl3,
  lib,
  fna3d,
  libGL
}:

let
  pname = "DuckGameRebuilt";
  version = "1.4.8.5";

  DGR = stdenv.mkDerivation {
    inherit pname version;

    src = fetchurl {
      url = "https://github.com/TheFlyingFoool/DuckGameRebuilt/releases/download/v1.4.8.5/DuckGameRebuilt.zip";
      sha256 = "sha256-L3xgOSQqyOGli2R+DEgmypHTEoHQslRR0NqQfwnLp98=";
    };

    icon = fetchurl {
      url = "https://raw.githubusercontent.com/TheFlyingFoool/DuckGameRebuilt/refs/heads/master/icon.png";
      sha256 = "sha256-MwEYbrqHG9tzQ0EhU6UPpUylDVnHzi1XUTI4KhKOY2w=";
    };

    dontBuild = true;
    dontConfigure = true;
    dontStrip = true;

    nativeBuildInputs = [ unzip ];

    sourceRoot = ".";

    unpackPhase = ''
      mkdir -p $out/bin
      unzip $src -d $out/bin
    '';

    installPhase = ''
      chmod +x $out/bin/DuckGame.sh
      ln -s /tmp/DGR_tempPlayLevel.lev $out/bin/Content/_tempPlayLevel.lev
      ln -s /tmp/DGR_outputlog.txt $out/bin/outputlog.txt
      ln -s /tmp/DGR_ducklog.txt $out/bin/ducklog.txt

      rm $out/bin/libSDL3.so.0 $out/bin/libFNA3D.so.0 $out/bin/libSDL2-2.0.so.0

      cp $icon $out/duckgamerebuilt.png
    '';
  };
  desktopItem = makeDesktopItem {
    name = "Duck Game Rebuilt";
    exec = "DuckGameRebuilt";
    genericName = "Duck Game decompiled & rebuilt with some added features";
    desktopName = "Duck Game Rebuilt";
    icon = "duckgamerebuilt";
  };
in

buildFHSEnv {
  name = pname;
  targetPkgs = pkgs: [
    mono
    sdl3
    fna3d
    libGL
  ];

  extraInstallCommands = ''
    mkdir -p $out/share/icons/hicolor/256x256/apps $out/share/applications
    ln -s ${DGR}/duckgamerebuilt.png $out/share/icons/hicolor/256x256/apps/duckgamerebuilt.png
    ln -s ${desktopItem}/share/applications/* $out/share/applications/
  '';

  profile = ''export LD_LIBRARY_PATH="/run/opengl-driver/lib:/run/opengl-driver-32/lib"'';
  runScript = "${DGR}/bin/DuckGame.sh -norebuiltupdates";
}
