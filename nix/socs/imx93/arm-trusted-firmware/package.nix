{ buildArmTrustedFirmware, openssl }:
buildArmTrustedFirmware {
  platform = "imx93";
  filesToInstall = [ "build/imx93/release/bl31.bin" ];

  # Drop the RK3399 Cortex-M0 toolchain nixpkgs adds for every platform.
  rk3399-m0-oc-parameter = null;
  nativeBuildInputs = [ openssl ];

  allowedReferences = [ ];
  extraMeta.platforms = [ "aarch64-linux" ];
}
