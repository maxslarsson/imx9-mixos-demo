# imx95-base plus touchscreen-qt, which Qt Quick paints on the CPU and linuxfb shows through DRM without a compositor.
{ pkgs, ... }:
let
  # The image is built against musl, but Qt comes from the glibc set, which the binary cache covers.
  native = pkgs.pkgsCross.aarch64-multiplatform;

  kiosk = pkgs.writeScript "qt-kiosk" ''
    #!/bin/sh
    set -e

    # Qt's evdev input finds devices by their udev tags, so tag the ones already present.
    while [ ! -S /run/udev/control ]; do sleep 0.2; done
    ${native.eudev}/bin/udevadm trigger --action=add --subsystem-match=input
    ${native.eudev}/bin/udevadm settle --timeout=5

    # linuxfb shows dumb buffers through DRM, so no GPU or EGL is needed.
    export QT_QPA_PLATFORM=linuxfb QT_QPA_FB_DRM=1 QT_QPA_FB_HIDECURSOR=1
    # QEMU's tablet sends absolute positions, which Qt's evdev mouse otherwise reads as touchpad motion. The board's touchscreen goes through evdevtouch.
    export QT_QPA_EVDEV_MOUSE_PARAMETERS=abs
    exec ${native.imx95.touchscreen-qt}/bin/touchscreen-qt
  '';
in
{
  imports = [ ../imx95-base ];

  # mdev manages /dev; udevd only runs this rule so Qt knows each input device's type.
  etc."udev/rules.d/60-kiosk-input.rules".source = pkgs.writeText "60-kiosk-input.rules" ''
    ACTION!="remove", SUBSYSTEM=="input", ENV{ID_INPUT}=="", IMPORT{builtin}="input_id"
  '';

  services = {
    udevd.run = "${native.eudev}/bin/udevd";
    # Root, because linuxfb opens the card and Qt opens the input devices, with no seat manager.
    kiosk.run = "${kiosk}";
  };
}
