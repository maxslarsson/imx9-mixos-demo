{ config, pkgs, ... }:
let
  inherit (config.boot.kernelPackages) kernel;
  # imx93_var_som_defconfig CONFIG_SYS_LOAD_ADDR=0x80400000.
  loadAddr = "0x80400000";
  # U-Boot unpacks this to loadAddr (CONFIG_ZSTD in nix/socs/imx93/uboot).
  kernelZst = pkgs.runCommand "Image.zst" {
    nativeBuildInputs = [ pkgs.buildPackages.zstd ];
    allowedReferences = [ ];
  } "zstd -19 -q -c ${kernel}/Image > $out";
  # The embedded erofs store contains store hashes, so skip the reference scan.
  imageAttrs = {
    __structuredAttrs = true;
    unsafeDiscardReferences.out = true;
  };
  # Undo MixOS's outer xz; the store is already zstd inside erofs.
  initrdCpio = pkgs.runCommand "initrd.cpio" (
    imageAttrs // { nativeBuildInputs = [ pkgs.buildPackages.xz ]; }
  ) "xz -dc ${config.system.build.initrd}/initrd > $out";
  its = pkgs.writeText "fitImage.its" ''
    /dts-v1/;

    / {
      description = "FIT image with kernel, initrd and DTB";
      #address-cells = <1>;

      images {
        kernel {
          description = "kernel";
          data = /incbin/("${kernelZst}");
          type = "kernel";
          load = <${loadAddr}>;
          entry = <${loadAddr}>;
          arch = "arm64";
          os = "linux";
          compression = "zstd";
          hash { algo = "crc32"; };
        };

        fdt-0 {
          description = "dtb";
          data = /incbin/("${kernel}/dtbs/freescale/imx93-var-som-symphony.dtb");
          type = "flat_dt";
          arch = "arm64";
          compression = "none";
          hash { algo = "crc32"; };
        };

        initrd {
          description = "initrd";
          data = /incbin/("${initrdCpio}");
          type = "ramdisk";
          arch = "arm64";
          os = "linux";
          compression = "none";
          hash { algo = "crc32"; };
        };
      };

      configurations {
        default = "imx93-var-som-symphony";

        imx93-var-som-symphony {
          description = "imx93-var-som-symphony";
          kernel = "kernel";
          fdt = "fdt-0";
          ramdisk = "initrd";
        };
      };
    };
  '';
in
{
  system.build.fitImage =
    pkgs.runCommand "fit-image"
      (
        imageAttrs
        // {
          nativeBuildInputs = with pkgs.buildPackages; [
            ubootTools
            dtc
          ];
        }
      )
      ''
        mkdir $out
        mkimage -f ${its} $out/fitImage.itb
      '';
}
