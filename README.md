# imx9-mixos-demo

Linux images for two Variscite i.MX9 boards. Every image boots into the same smart-home touchscreen UI, written three times: in C with [LVGL](https://lvgl.io), as a React app in [WPE WebKit](https://wpewebkit.org), and in [Qt Quick](https://doc.qt.io/qt-6/qtquick-index.html). The images are built with Nix and [MixOS](https://codeberg.org/jmbaur/mixos), a minimal Linux built with Nix.

| Images | System on module | Carrier board |
| --- | --- | --- |
| `imx93-*` | Variscite VAR-SOM-MX93 (NXP i.MX93) | Symphony |
| `imx95-*` | Variscite DART-MX95 (NXP i.MX95) | Sonata |

> [!NOTE]
> Mainline Linux has no driver for the i.MX95's display controller yet, so on the DART-MX95 dev board the UI won't show up out of the box. You get the serial console, and QEMU shows the apps. Ethernet is off on the i.MX95 too, because it sits on PCI, which the shared kernel turns off. I've only booted the i.MX95 images in QEMU.

## Images

Each board gets all four images, so there are eight SD images. Both boards' images are the same size to within 0.1 MB.

| Image | What it runs | SD image |
| --- | --- | ---: |
| `base` | A root shell on the serial console. The other three images build on it. | 39.8 MB |
| `lvgl` | The LVGL app from `touchscreen-lvgl/`. | 42.9 MB |
| `web` | The React app from `touchscreen-web/` in WPE WebKit. | 356.5 MB |
| `qt` | The Qt Quick app from `touchscreen-qt/`. | 339.7 MB |

All three apps draw straight to the display, with no compositor.

| LVGL | Web | Qt |
| --- | --- | --- |
| ![LVGL Home screen](touchscreen-lvgl/screenshot.png) | ![Web Home screen](touchscreen-web/screenshot.png) | ![Qt Home screen](touchscreen-qt/screenshot.png) |

## How to run

GitHub Actions builds all eight SD images on every push to `main`. Download one from the [CI runs](https://github.com/maxslarsson/imx9-mixos-demo/actions/workflows/nix.yml) or with `gh`, write it to an SD card, and boot the board from it:

```sh
gh run download -n imx93-qt-sd.img
sudo dd if=imx93-qt-sd.img of=/dev/sdX bs=4M conv=fsync  # /dev/sdX is your SD card
```

Without a board, boot any image in QEMU. Each runner is named after its image:

```sh
nix run .#imx93-qt-qemu
```

The app images open a 1280×800 window with a touch tablet, and the serial console stays in your terminal. Press Ctrl-A and then x to quit. QEMU boots a U-Boot built for QEMU, not the board's `flash.bin`.

To build an SD image yourself, use aarch64-linux, or a Mac with a Linux builder. The image ends up in `result/sd.img`.

```sh
nix build .#mixosConfigurations.imx93-qt.config.system.build.sdImage
```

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
| SD image | 42.9 MB | 356.5 MB | 339.7 MB |
| First Home frame after the kernel starts | 0.8 s | 5.1 s | not measured |
| CPU while tapping, share of one vCPU | 9.9% | 44.0% | not measured |
| CPU while idle on Home, share of one vCPU | 0.3% | 1.6% | not measured |

WPE's DRM platform can only show GPU buffers, and the i.MX93 has no GPU. So WebKit composites through llvmpipe, which emulates OpenGL on the CPU. That costs about 3 s of shader compiling on every boot, and libLLVM alone is 185 MB.

Qt needs no GPU. Qt Quick paints on the CPU and Qt's `linuxfb` platform shows each frame in a DRM dumb buffer. The Qt image is big mostly because it uses nixpkgs' desktop Qt, which carries static libraries, tools, and a GTK 3 theme plugin.

The runtime numbers are medians of 5 boots of each i.MX93 image in QEMU on an Apple M2 Max, with 2 vCPUs and 2 GiB of RAM. They count from U-Boot's `Starting kernel`. Read them as a comparison between the apps, not as board numbers.

## Repository layout

- `nix/mixos-configurations/` has one folder per image.
- `nix/pkgs/` has the packages both boards share, including the kernel and the three apps.
- `nix/socs/` has each SoC's boot firmware.
- `nix/packages.nix` defines the QEMU runners.
- `touchscreen-lvgl/`, `touchscreen-web/`, and `touchscreen-qt/` hold the app sources.
