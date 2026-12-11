{
  buildUBoot,
  fetchFromGitHub,
  arm-trusted-firmware,
  firmware-imx,
  firmware-ele-imx,
  imx-oei,
  imx-sm,
}:
let
  # Above the kernel and clear of the ELE shared buffer at 0x98000000.
  fitAddr = "0xA0000000";

  # Boot the initrd in place, not relocated into bootm_size's 256 MiB.
  keepInitrd = "setenv initrd_high 0xffffffffffffffff";
  # Variscite's fdt_high=~0 makes bootm fail on the DT inside the FIT.
  relocateFdt = "setenv fdt_high";

  bootcmd = "${relocateFdt} && ${keepInitrd} && load mmc 1:1 ${fitAddr} fitImage.itb && bootm ${fitAddr}";
in
# Upstream U-Boot has no DART-MX95 board, so this builds Variscite's fork.
buildUBoot {
  version = "2026.04-var01";
  src = fetchFromGitHub {
    owner = "varigit";
    repo = "uboot-imx";
    rev = "82649f577f7e238c35b6bc4380515cc57e1a76cd";
    hash = "sha256-/CJdzE4P4Z68X7QmWkAahs1vT3u4kFhzFGoI92DzuSo=";
  };
  # The fork leaves binman off, since Variscite uses imx-mkimage.
  extraPatches = [ ./select-binman.patch ];

  defconfig = "imx95_var_dart_defconfig";
  filesToInstall = [ "flash.bin" ];
  extraConfig = ''
    CONFIG_ZSTD=y
    CONFIG_BOOTCOMMAND="${bootcmd}"
  '';

  # binman (arch/arm/dts/imx95-u-boot.dtsi) picks these up from the build dir.
  preBuild = ''
    cp ${arm-trusted-firmware}/bl31.bin ${firmware-imx}/* ${firmware-ele-imx}/* ${imx-oei}/* ${imx-sm}/* .
  '';

  # hydra-build-products refers to $out itself.
  allowedReferences = [ "out" ];
  extraMeta.platforms = [ "aarch64-linux" ];
}
