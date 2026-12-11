{ buildArmTrustedFirmware, openssl }:
buildArmTrustedFirmware {
  platform = "imx95";
  filesToInstall = [ "build/imx95/release/bl31.bin" ];
  # TF-A 2.14's SCMI driver has an unused variable that fails GCC 16's -Werror.
  extraMakeFlags = [ "E=0" ];

  # Drop the RK3399 Cortex-M0 toolchain nixpkgs adds for every platform.
  rk3399-m0-oc-parameter = null;
  nativeBuildInputs = [ openssl ];

  allowedReferences = [ ];
  extraMeta.platforms = [ "aarch64-linux" ];
}
