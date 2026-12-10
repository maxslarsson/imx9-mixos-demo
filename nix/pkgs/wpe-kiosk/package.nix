{
  runCommand,
  runCommandCC,
  writeScriptBin,
  pkg-config,
  eudev,
  inter,
  libxkbcommon,
  makeFontsConf,
  mesa-swrast,
  shared-mime-info,
  touchscreen-web,
  wpewebkit,
}:
let
  # kiosk.c: one fullscreen web view.
  launcher =
    runCommandCC "wpe-kiosk-launcher"
      {
        nativeBuildInputs = [ pkg-config ];
        # WebKit's headers include xkbcommon.h without listing it in their .pc file.
        buildInputs = [
          libxkbcommon
          wpewebkit
        ];
      }
      ''
        $CC ${./kiosk.c} -o $out $(pkg-config --cflags --libs wpe-webkit-2.0)
      '';

  # WebKit types file:// pages with the MIME database, whose top-level files are 0.4 MB of shared-mime-info's 9.9 MB.
  mimeData = runCommand "mime-data" { } ''
    mkdir -p $out/share/mime
    find ${shared-mime-info}/share/mime -maxdepth 1 -type f -exec cp {} $out/share/mime/ \;
  '';

  fontsConf = makeFontsConf { fontDirectories = [ inter ]; };
in
writeScriptBin "wpe-kiosk" ''
  #!/bin/sh
  set -e

  # libinput ignores devices udev hasn't tagged, so tag the ones already present.
  while [ ! -S /run/udev/control ]; do sleep 0.2; done
  ${eudev}/bin/udevadm trigger --action=add --subsystem-match=input
  ${eudev}/bin/udevadm settle --timeout=5

  # The i.MX93 has no GPU, so Skia paints on the CPU and llvmpipe gives WPE's DRM platform its GBM and EGL.
  export WPE_DISPLAY=drm WEBKIT_SKIA_ENABLE_CPU_RENDERING=1
  export __EGL_VENDOR_LIBRARY_FILENAMES=${mesa-swrast}/share/glvnd/egl_vendor.d/50_mesa.json GBM_BACKENDS_PATH=${mesa-swrast}/lib/gbm
  export FONTCONFIG_FILE=${fontsConf} XDG_DATA_DIRS=${mimeData}/share
  exec ${launcher} "file://${touchscreen-web}/index.html?kiosk"
''
