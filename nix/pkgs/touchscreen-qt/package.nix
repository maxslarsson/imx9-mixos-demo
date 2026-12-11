{
  lib,
  stdenv,
  cmake,
  ninja,
  qt6,
  inter,
}:
let
  root = ../../../touchscreen-qt;
in
stdenv.mkDerivation {
  pname = "touchscreen-qt";
  version = "0.1.0";

  src = lib.fileset.toSource {
    inherit root;
    fileset = lib.fileset.unions [
      (root + "/CMakeLists.txt")
      (root + "/src")
      (lib.fileset.fileFilter (file: file.hasExt "qml") root)
      (root + "/house")
    ];
  };

  nativeBuildInputs = [
    cmake
    ninja
    qt6.wrapQtAppsHook
  ];
  buildInputs = [
    qt6.qtbase
    qt6.qtdeclarative
  ];

  cmakeFlags = [ "-DINTER_TTC=${inter}/share/fonts/truetype/Inter.ttc" ];

  meta = {
    description = "Demo replica of a wall-mounted smart-home touchscreen UI, on Qt Quick";
    mainProgram = "touchscreen-qt";
    platforms = lib.platforms.linux ++ lib.platforms.darwin;
  };
}
