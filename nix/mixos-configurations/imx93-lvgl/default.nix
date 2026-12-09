{ pkgs, ... }:
{
  imports = [ ../imx93-base ];

  # Root to be DRM master; runsv restarts it until the display driver loads.
  services.kiosk.run = "${pkgs.imx93.touchscreen-lvgl}/bin/touchscreen-lvgl";
}
