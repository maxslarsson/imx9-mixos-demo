# imx9-mixos-demo

Linux images for two Variscite i.MX9 boards. Every image boots into the same smart-home touchscreen UI, written three times: in C with [LVGL](https://lvgl.io), as a React app in [WPE WebKit](https://wpewebkit.org), and in [Qt Quick](https://doc.qt.io/qt-6/qtquick-index.html). The images are built with Nix and [MixOS](https://codeberg.org/jmbaur/mixos), a minimal Linux built with Nix.

| Images | System on module | Carrier board |
| --- | --- | --- |
| `imx93-*` | Variscite VAR-SOM-MX93 (NXP i.MX93) | Symphony |
| `imx95-*` | Variscite DART-MX95 (NXP i.MX95) | Sonata |

## Images

Each board gets all four images, so there are eight SD images. Both boards' images are within 1.1 MB of each other.

| Image | What it runs | SD image |
| --- | --- | ---: |
| `base` | A root shell on the serial console. The other three images build on it. | 46.1 MB |
| `lvgl` | The LVGL app from `touchscreen-lvgl/`. | 48.2 MB |
| `web` | The React app from `touchscreen-web/` in WPE WebKit. | 361.7 MB |
| `qt` | The Qt Quick app from `touchscreen-qt/`. | 346.0 MB\* |

\* With nixpkgs' stock Qt, built for desktops. A trimmed Qt could bring it to about 130 MB, as [explained below](#lvgl-wpe-and-qt-compared).

All three apps draw straight to the display, with no compositor.

| LVGL | Web | Qt |
| --- | --- | --- |
| ![LVGL Home screen](touchscreen-lvgl/screenshot.png) | ![Web Home screen](touchscreen-web/screenshot.png) | ![Qt Home screen](touchscreen-qt/screenshot.png) |

## How to run

There are eight configurations, one for each board and image: `imx93-base`, `imx93-lvgl`, `imx93-web`, `imx93-qt`, `imx95-base`, `imx95-lvgl`, `imx95-web`, and `imx95-qt`.

### Flash a board

Download an SD image from the [latest release](https://github.com/maxslarsson/imx9-mixos-demo/releases/latest), write it to an SD card, and boot the board from it:

```sh
curl -LO https://github.com/maxslarsson/imx9-mixos-demo/releases/latest/download/imx93-qt-sd.img
sudo dd if=imx93-qt-sd.img of=/dev/sdX bs=4M conv=fsync  # /dev/sdX is your SD card
```

Each release on the [Releases page](https://github.com/maxslarsson/imx9-mixos-demo/releases) has all eight SD images. Pushing a tag that starts with `v`, such as `v0.1.0`, publishes a release. GitHub Actions also builds the eight images on every push to `main`. For a commit newer than the latest release, download them from the [CI runs](https://github.com/maxslarsson/imx9-mixos-demo/actions/workflows/nix.yml).

### Build an SD image

Builds run on aarch64-linux, or on a Mac with a Linux builder. Each one leaves its image in `result/sd.img`.

```sh
nix build .#mixosConfigurations.imx93-base.config.system.build.sdImage
nix build .#mixosConfigurations.imx93-lvgl.config.system.build.sdImage
nix build .#mixosConfigurations.imx93-web.config.system.build.sdImage
nix build .#mixosConfigurations.imx93-qt.config.system.build.sdImage
nix build .#mixosConfigurations.imx95-base.config.system.build.sdImage
nix build .#mixosConfigurations.imx95-lvgl.config.system.build.sdImage
nix build .#mixosConfigurations.imx95-web.config.system.build.sdImage
nix build .#mixosConfigurations.imx95-qt.config.system.build.sdImage
```

### Boot in QEMU

```sh
nix run .#imx93-base-qemu
nix run .#imx93-lvgl-qemu
nix run .#imx93-web-qemu
nix run .#imx93-qt-qemu
nix run .#imx95-base-qemu
nix run .#imx95-lvgl-qemu
nix run .#imx95-web-qemu
nix run .#imx95-qt-qemu
```

The app images open a 1280×800 window with a touch tablet, and the serial console stays in your terminal. Press Ctrl-A and then x to quit. QEMU boots a U-Boot built for QEMU, not the board's `flash.bin`.

### Emulate the Cortex-A55

By default QEMU runs the guest on your machine's own cores, through HVF on a Mac or KVM on Linux. That's fast, but it isn't the CPU the boards have. Set `QEMU_EMULATE=1` to emulate their Cortex-A55 cores in software instead:

```sh
QEMU_EMULATE=1 nix run .#imx93-qt-qemu
```

The guest then sees only what an A55 has, Armv8.2-A without SVE, and runs several times slower. The Qt app's first Home frame comes about 7 s after the kernel starts, against 1.3 s on the host's cores. It's still not a timing model of the chip, because QEMU doesn't emulate the A55's pipeline or caches. On an x86_64 Linux machine QEMU always emulates, since it can't run Arm code natively.

## Why Nix

I picked Nix because I like it, and because Northwood and Anduril both use it for deterministic builds. Nix pins every input, down to the compiler and NXP's firmware blobs, so a given commit builds the same image on my laptop and in CI.

I tried to keep the Nix plain so that people who don't know Nix can still follow it. Each image is one folder in `nix/mixos-configurations/`, and each package is one `package.nix` file.

## How it boots

U-Boot loads `fitImage.itb` from the SD card's FAT partition. The FIT holds a Linux 7.3 kernel, the device tree, and an initramfs with the whole system as one erofs image of the Nix store, so the system runs from RAM.

The i.MX93 boots upstream U-Boot. Upstream U-Boot has no DART-MX95, so the i.MX95 boots Variscite's [uboot-imx](https://github.com/varigit/uboot-imx) fork, with Variscite's [imx-oei](https://github.com/varigit/imx-oei) for DDR training (set up for the 8 GB module) and NXP's System Manager, [imx-sm](https://github.com/varigit/imx-sm).

## LVGL, WPE, and Qt compared

| | LVGL | WPE | Qt |
| --- | --- | --- | --- |
| App | 924 lines of C | 764 lines of TypeScript, 620 of CSS | 1,123 lines of QML, 97 of C++ |
| Runtime | LVGL 9.6, in a 1.5 MB binary | WPE WebKit (160 MB) and Mesa's llvmpipe (247 MB) | Qt 6.12, 290 MB |
| SD image | 48.2 MB | 361.7 MB | 346.0 MB\* |
| First Home frame after the kernel starts | 0.8 s | 3.7 s | 1.3 s |
| CPU while tapping, share of one vCPU | 9.6% | 39.8% | 6.3% |
| CPU while idle on Home, share of one vCPU | 0.4% | 0.8% | 0.1% |

\* With nixpkgs' stock Qt. The last paragraph below says how much smaller it could be.

WPE's DRM platform can only show GPU buffers, and the i.MX93 has no GPU. So WebKit composites through llvmpipe, which emulates OpenGL on the CPU. llvmpipe compiles its shaders through LLVM on every boot, and libLLVM alone is 185 MB.

Qt needs no GPU. Qt Quick paints on the CPU and Qt's `linuxfb` platform shows each frame in a DRM dumb buffer. The Qt image is big mostly because it uses nixpkgs' desktop Qt, which carries static libraries, tools, and a GTK 3 theme plugin.

The Qt image could be much smaller. In a test, I copied only the Qt libraries, `linuxfb` plugin, and QML modules the app loads into the image, the way `mesa-swrast` does for Mesa. That cut the SD image from 346 MB to 192 MB, with identical screenshots. Rebuilding qtbase without ICU, glib, D-Bus, OpenGL, and its network libraries would cut more, to about 130 MB by my estimate. A static Qt built against musl and linked into the app could get near 80 MB. I left all of this out to keep the Nix simple.

The runtime numbers are medians of 5 alternated boots of each i.MX93 image in QEMU on an Apple M2 Max, on the host's cores with 2 vCPUs and 2 GiB of RAM. The first Home frame is the earliest screen capture, taken every 0.2 s, after which the screen stops changing, counted from U-Boot's `Starting kernel`. CPU is the guest's busy time over 10 s, idle or with 8 taps 1.2 s apart. The three apps' ranges don't overlap in any row. Read the numbers as a comparison between the apps, not as board numbers.

## Repository layout

- `nix/mixos-configurations/` has one folder per image.
- `nix/pkgs/` has the packages both boards share, including the kernel and the three apps.
- `nix/socs/` has each SoC's boot firmware.
- `nix/packages.nix` defines the QEMU runners.
- `touchscreen-lvgl/`, `touchscreen-web/`, and `touchscreen-qt/` hold the app sources.
