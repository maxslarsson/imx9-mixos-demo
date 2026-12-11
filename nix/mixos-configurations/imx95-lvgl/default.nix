{ pkgs, ... }:
{
  imports = [ ../imx95-base ];

  # Root to be DRM master; runsv restarts it until the display driver loads.
  services.kiosk.run = "${pkgs.imx95.touchscreen-lvgl}/bin/touchscreen-lvgl";
}
