args@{ lib, linux_7_3, ... }:
let
  inherit (lib.kernel) module no yes;

  # SoC families from arm64 defconfig this board doesn't need.
  otherSocFamilies = [
    "ACTIONS"
    "AIROHA"
    "ALPINE"
    "APPLE"
    "ASPEED"
    "AXIADO"
    "BCM"
    "BERLIN"
    "BLAIZE"
    "BST"
    "CIX"
    "EXYNOS"
    "HISI"
    "INTEL_SOCFPGA"
    "K3"
    "KEEMBAY"
    "LAYERSCAPE"
    "LG1K"
    "MA35"
    "MEDIATEK"
    "MESON"
    "MICROCHIP"
    "MVEBU"
    "NPCM"
    "QCOM"
    "REALTEK"
    "RENESAS"
    "ROCKCHIP"
    "S32"
    "SEATTLE"
    "SOPHGO"
    "SPRD"
    "STM32"
    "SUNXI"
    "SYNQUACER"
    "TEGRA"
    "THUNDER"
    "THUNDER2"
    "UNIPHIER"
    "VEXPRESS"
    "VISCONTI"
    "XGENE"
    "ZYNQMP"
  ];
in
# arm64 defconfig plus what MixOS needs, minus hardware this board will never have.
linux_7_3.override (old: {
  enableCommonConfig = false;
  autoModules = false;
  structuredExtraConfig = {
    CC_OPTIMIZE_FOR_SIZE = yes;

    # Required by MixOS.
    EROFS_FS = yes;
    EROFS_FS_ZIP_LZMA = no;
    EROFS_FS_ZIP_ZSTD = yes;

    # The i.MX93 has no PCIe or SATA, boots from a device tree, and has one memory node.
    ACPI = no;
    ATA = no;
    NUMA = no;
    PCI = no;

    # The board's MIPI DSI host behind the LCDIF.
    DRM_IMX93_MIPI_DSI = module;
    # QEMU's virtio-mmio display and tablet, loaded by modalias.
    DRM_VIRTIO_GPU = module;
    VIRTIO_INPUT = module;
    # The kiosk owns the display; the shell lives on the serial console.
    FRAMEBUFFER_CONSOLE = no;
  }
  # Off after defconfig resolves, so symbols i.MX shares with them (PINCTRL) stay on.
  // lib.genAttrs (map (family: "ARCH_${family}") otherSocFamilies) (_: no);

  kernelPatches = old.kernelPatches ++ args.kernelPatches or [ ];
})
