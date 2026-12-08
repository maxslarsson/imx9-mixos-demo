{
  buildUBoot,
  arm-trusted-firmware,
  firmware-imx,
  firmware-ele-imx,
}:
let
  # Just above the DT's reserved-memory (0x87de0000-0x90000000).
  fitAddr = "0x90000000";

  # Boot the initrd in place; relocating it leaves only ~98 MiB below reserved-memory.
  keepInitrd = "setenv initrd_high 0xffffffffffffffff";

  bootcmd = "${keepInitrd} && load mmc 1:1 ${fitAddr} fitImage.itb && bootm ${fitAddr}";
in
buildUBoot {
  defconfig = "imx93_var_som_defconfig";
  filesToInstall = [ "flash.bin" ];
  extraConfig = ''
    CONFIG_ZSTD=y
    CONFIG_BOOTCOMMAND="${bootcmd}"
  '';

  # binman (arch/arm/dts/imx93-u-boot.dtsi) picks these up from the build dir.
  preBuild = ''
    cp ${arm-trusted-firmware}/bl31.bin ${firmware-imx}/* ${firmware-ele-imx}/* .
  '';

  # hydra-build-products refers to $out itself.
  allowedReferences = [ "out" ];
  extraMeta.platforms = [ "aarch64-linux" ];
}
