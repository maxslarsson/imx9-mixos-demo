{
  lib,
  stdenv,
  buildPackages,
  fetchFromGitHub,
  pkg-config,
  lv_font_conv,
  inter,
  lucide,
  libdrm,
  SDL2,
}:
let
  # SDL on Darwin, DRM and evdev on Linux.
  sdl = stdenv.hostPlatform.isDarwin;
in
stdenv.mkDerivation (finalAttrs: {
  pname = "touchscreen-lvgl";
  version = "0.1.0";

  src = lib.fileset.toSource {
    root = ../../../touchscreen-lvgl;
    fileset = lib.fileset.unions [
      ../../../touchscreen-lvgl/Makefile
      ../../../touchscreen-lvgl/lv_conf.h
      ../../../touchscreen-lvgl/src
      ../../../touchscreen-lvgl/tools/fonts.py
      ../../../touchscreen-lvgl/house
    ];
  };

  lvgl = fetchFromGitHub {
    owner = "lvgl";
    repo = "lvgl";
    tag = "v9.6.0";
    hash = "sha256-CF+Vd0f+oONispeiPZpnnLwlBm/EQsJWa177SgNB9Oo=";
  };

  nativeBuildInputs = [
    pkg-config
    lv_font_conv
    (buildPackages.python3.withPackages (ps: [ ps.fonttools ]))
  ];
  buildInputs =
    if sdl then
      [ SDL2 ]
    else
      # The core library only: no Intel (PCI) GPU support and no valgrind annotations.
      [
        (libdrm.override {
          withIntel = false;
          withValgrind = false;
        })
      ];

  makeFlags = [
    "BACKEND=${if sdl then "sdl" else "drm"}"
    "LVGL_DIR=${finalAttrs.lvgl}"
    "INTER_TTC=${inter}/share/fonts/truetype/Inter.ttc"
    "LUCIDE_TTF=${lucide}/share/fonts/truetype/Lucide.ttf"
    "PREFIX=${placeholder "out"}"
    "ASSET_DIR=${placeholder "out"}/share/touchscreen-lvgl"
  ];
  enableParallelBuilding = true;

  meta = {
    description = "Demo replica of a wall-mounted smart-home touchscreen UI, on LVGL";
    mainProgram = "touchscreen-lvgl";
    platforms = lib.platforms.linux ++ lib.platforms.darwin;
  };
})
