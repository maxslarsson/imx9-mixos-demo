# imx93-base plus touchscreen-web in WPE WebKit, which draws straight to DRM without a compositor.
{ pkgs, ... }:
let
  # The image is built against musl, but WebKit's libraries come from the glibc set, which the binary cache covers.
  native = pkgs.pkgsCross.aarch64-multiplatform;
in
{
  imports = [ ../imx93-base ];

  # mdev manages /dev; udevd only runs this rule so libinput knows each input device's type.
  etc."udev/rules.d/60-kiosk-input.rules".source = pkgs.writeText "60-kiosk-input.rules" ''
    ACTION!="remove", SUBSYSTEM=="input", ENV{ID_INPUT}=="", IMPORT{builtin}="input_id"
  '';

  services = {
    udevd.run = "${native.eudev}/bin/udevd";
    # Root, because WPE's DRM platform opens the card and input devices itself, with no seat manager.
    kiosk.run = "${native.imx93.wpe-kiosk}/bin/wpe-kiosk";
  };
}
