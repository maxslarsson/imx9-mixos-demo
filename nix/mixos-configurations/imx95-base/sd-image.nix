{ config, pkgs, ... }:
let
  # Native set on the aarch64 builder; firmware links no libc.
  flashBin = "${pkgs.pkgsCross.aarch64-multiplatform.imx95.uboot}/flash.bin";
  # The i.MX95 boot ROM reads the boot container at 32 KiB on SD.
  flashBinOffsetKiB = 32;
  # imx95_var_dart_defconfig CONFIG_ENV_OFFSET=0x700000.
  envOffsetMiB = 7;
  # U-Boot's bootcmd loads fitImage.itb from this partition (mmc 1:1).
  bootStartMiB = 8;
in
{
  system.build.sdImage =
    pkgs.runCommand "sd-image"
      {
        nativeBuildInputs = with pkgs.buildPackages; [
          dosfstools
          mtools
          util-linux
        ];
        # The FIT embeds the store, so skip the reference scan.
        __structuredAttrs = true;
        unsafeDiscardReferences.out = true;
      }
      ''
        fit=${config.system.build.fitImage}/fitImage.itb
        # The FIT rounded up to MiB, plus 1 MiB for the FAT tables and root directory.
        bootSizeMiB=$(( ($(stat -c %s $fit) + 1048575) / 1048576 + 1 ))

        truncate -s $(( ${toString bootStartMiB} + bootSizeMiB ))M sd.img
        sfdisk --no-reread --no-tell-kernel sd.img <<EOF
          label: dos
          label-id: 0x75706c66
          start=${toString bootStartMiB}M, size=''${bootSizeMiB}M, type=e, bootable
        EOF

        flashBinEnd=$(( ${toString flashBinOffsetKiB} * 1024 + $(stat -c %s ${flashBin}) ))
        if [ "$flashBinEnd" -gt ${toString (envOffsetMiB * 1024 * 1024)} ]; then
          echo "flash.bin ends at $flashBinEnd, past the U-Boot env at ${toString envOffsetMiB} MiB" >&2
          exit 1
        fi
        dd if=${flashBin} of=sd.img bs=1K seek=${toString flashBinOffsetKiB} conv=notrunc status=none

        truncate -s ''${bootSizeMiB}M boot.img
        # FAT16 fits a partition of any FIT size; FAT32 needs at least about 33 MiB.
        mkfs.vfat --invariant -F 16 -n BOOT boot.img
        cp $fit .
        touch -d 2000-01-01 fitImage.itb
        mcopy -m -i boot.img fitImage.itb ::/fitImage.itb
        dd if=boot.img of=sd.img bs=1M seek=${toString bootStartMiB} conv=notrunc status=none

        install -Dm644 sd.img $out/sd.img
      '';
}
