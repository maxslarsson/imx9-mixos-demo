{ inputs, pkgs, ... }:
{
  imports = [
    ./fit-image.nix
    ./sd-image.nix
  ];

  nixpkgs.pkgs = import inputs.nixpkgs {
    localSystem = "aarch64-linux";
    crossSystem = {
      config = "aarch64-unknown-linux-musl";
      gcc.cpu = "cortex-a55";
    };
    config.allowUnfree = true;
    overlays = [
      inputs.mixos.overlays.default
      inputs.self.overlays.default
    ];
  };

  boot.kernelPackages = pkgs.linuxPackagesFor pkgs.imx93.linux;
  # U-Boot leaves wdog3 running; MixOS arms /dev/watchdog after loading these.
  boot.kernelModules = [ "imx7ulp_wdt" ];

  init.shell = {
    tty = "console";
    action = "askfirst";
    # Reopens /dev/console's real tty so the shell gets job control.
    process = "/bin/cttyhack /bin/sh";
  };

  users.root = {
    uid = 0;
    gid = 0;
    shell = "/bin/sh";
    home = "/root";
  };
  groups.root.id = 0;
}
