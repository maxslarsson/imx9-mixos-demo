inputs:
let
  inherit (inputs.nixpkgs) lib;
  inherit (inputs.self) mixosConfigurations;

  # Above both boards' kernels.
  loadAddr = "0xA0000000";

  # QEMU can't run either board's flash.bin, so this U-Boot boots the FIT.
  uboot = inputs.self.legacyPackages.aarch64-linux.buildUBoot {
    defconfig = "qemu_arm64_defconfig";
    filesToInstall = [ "u-boot.bin" ];
    extraConfig = ''
      # CONFIG_BLOBLIST is not set
      CONFIG_ZSTD=y
      CONFIG_BOOTCOMMAND="load virtio 0:1 ${loadAddr} fitImage.itb && bootm ${loadAddr} ${loadAddr} ''${fdtcontroladdr}"
    '';
    extraMeta.platforms = [ "aarch64-linux" ];
  };

  # Each entry is one QEMU option and its value, written into the runner's command line as is.
  accelOptions = {
    aarch64-darwin = [ "-accel hvf" ];
    aarch64-linux = [
      "-accel kvm"
      "-accel tcg"
    ];
    x86_64-linux = [ "-accel tcg" ];
  };

  bootOptions = mixos: [
    # 2G covers both kernels and the FIT at loadAddr.
    "-M virt"
    "-smp 2"
    "-m 2G"
    # Ctrl-A x quits.
    "-serial mon:stdio"
    "-bios ${uboot}/u-boot.bin"
    "-drive if=none,id=sd,format=raw,readonly=on,file=${mixos.config.system.build.sdImage}/sd.img"
    "-device virtio-blk-device,drive=sd"
  ];

  screenOptions = [
    # virtio-gpu and virtio-input need modern virtio-mmio.
    "-global virtio-mmio.force-legacy=false"
    "-device virtio-gpu-device,xres=1280,yres=800"
    "-device virtio-tablet-device"
    "-device virtio-keyboard-device"
  ];

  # Boots a MixOS configuration's SD image in QEMU, with a window and touch tablet if withScreen is true.
  mkQemuRunner =
    pkgs: mixos: withScreen:
    let
      inherit (pkgs.stdenv.hostPlatform) isDarwin system;

      displayOptions =
        if !withScreen then
          [ "-display none" ]
        else if isDarwin then
          # The kiosk draws no cursor, and Cocoa hides the Mac's.
          screenOptions ++ [ "-display cocoa,show-cursor=on" ]
        else
          screenOptions;
    in
    pkgs.writeShellApplication {
      name = "qemu-run";
      text = ''
        # QEMU_EMULATE=1 emulates the boards' Cortex-A55 cores instead of running the guest on the host's.
        if [ "''${QEMU_EMULATE:-0}" = 1 ]; then
          cpu=(-accel tcg -cpu cortex-a55)
        else
          cpu=(${toString accelOptions.${system}} -cpu max)
        fi
        exec ${pkgs.qemu}/bin/qemu-system-aarch64 \
          "''${cpu[@]}" \
          ${toString (bootOptions mixos)} \
          ${toString displayOptions} \
          "$@"
      '';
    };
in
lib.mapAttrs (_: pkgs: {
  imx93-base-qemu = mkQemuRunner pkgs mixosConfigurations.imx93-base false;
  imx93-lvgl-qemu = mkQemuRunner pkgs mixosConfigurations.imx93-lvgl true;
  imx93-web-qemu = mkQemuRunner pkgs mixosConfigurations.imx93-web true;
  imx93-qt-qemu = mkQemuRunner pkgs mixosConfigurations.imx93-qt true;
  imx95-base-qemu = mkQemuRunner pkgs mixosConfigurations.imx95-base false;
  imx95-lvgl-qemu = mkQemuRunner pkgs mixosConfigurations.imx95-lvgl true;
  imx95-web-qemu = mkQemuRunner pkgs mixosConfigurations.imx95-web true;
  imx95-qt-qemu = mkQemuRunner pkgs mixosConfigurations.imx95-qt true;
}) inputs.self.legacyPackages
