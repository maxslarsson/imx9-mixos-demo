inputs:
let
  inherit (inputs.nixpkgs) lib;
  inherit (inputs.self) mixosConfigurations;
  uboot = inputs.self.legacyPackages.aarch64-linux.imx93.uboot.qemu;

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
    # 2G covers the kernel at 0x80400000 and the FIT at 0x90000000.
    "-M virt"
    "-cpu max"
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
        exec ${pkgs.qemu}/bin/qemu-system-aarch64 \
          ${toString accelOptions.${system}} \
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
}) inputs.self.legacyPackages
