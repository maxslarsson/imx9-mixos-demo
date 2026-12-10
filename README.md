# imx93-mixos-demo

This repository builds Linux images for the Variscite VAR-SOM-MX93, an NXP i.MX93 module, on the Symphony carrier board. It uses Nix and [MixOS](https://codeberg.org/jmbaur/mixos), a minimal Linux system built with Nix.

U-Boot loads `fitImage.itb` from the SD card's FAT partition. The FIT holds a zstd-compressed Linux 7.3 kernel, the device tree, and the initramfs. The initramfs carries the whole system as one erofs image of the Nix store, and the system runs from RAM.

## Images

`nix/mixos-configurations/` has one folder per image.

| Image | What it runs |
| --- | --- |
| `imx93-base` | A root shell on the serial console. The other two images import it. |
| `imx93-lvgl` | The LVGL app from `touchscreen-lvgl/`, drawing straight to the display. |
| `imx93-web` | The React app from `touchscreen-web/` in WPE WebKit, drawing straight to the display without a compositor. `nix/pkgs/wpe-kiosk/kiosk.c` opens it in one fullscreen web view. |

[LVGL](https://lvgl.io) is a small C library for drawing user interfaces on embedded displays. The LVGL app compiles it into a single binary. [WPE WebKit](https://wpewebkit.org) is WebKit, the browser engine behind Safari, built for embedded devices. It renders web pages full screen with no desktop toolkit or browser window.

Both apps draw the same smart-home touchscreen UI. Each app keeps its own copy of the house renders in its `house` folder.

| LVGL | Web |
| --- | --- |
| ![LVGL Home screen](touchscreen-lvgl/screenshot.png) | ![Web Home screen](touchscreen-web/screenshot.png) |

## Repository layout

- `flake.nix` lists the outputs. Each output is built by the file in `nix/` with the same name.
- `nix/pkgs/` holds the `imx93` package set: NXP's firmware, `arm-trusted-firmware`, `uboot`, `linux`, both apps, and the web app's `wpewebkit`, `mesa-swrast` and `wpe-kiosk`.
- `nix/packages.nix` defines the QEMU runners.
- `touchscreen-lvgl/` and `touchscreen-web/` hold the app sources.

## Build and run

The images build on aarch64-linux. On a Mac, use a Linux builder.

```sh
nix build .#mixosConfigurations.imx93-lvgl.config.system.build.sdImage
```

The SD image is `result/sd.img`.

Each image has a QEMU runner that boots its SD image through U-Boot:

```sh
nix run .#imx93-base-qemu
nix run .#imx93-lvgl-qemu
nix run .#imx93-web-qemu
```

The LVGL and web runners open a 1280×800 window with a touch tablet. The serial console stays in the terminal. To quit, press Ctrl-A and then x.

## Image sizes

| | `imx93-base` | `imx93-lvgl` | `imx93-web` |
| --- | ---: | ---: | ---: |
| Kernel `Image` | 20.1 MB | 20.1 MB | 20.1 MB |
| Kernel `Image.zst` in the FIT | 7.0 MB | 7.0 MB | 7.0 MB |
| erofs store | 19.2 MB | 22.1 MB | 336.3 MB |
| Initramfs | 22.7 MB | 25.6 MB | 339.8 MB |
| FIT | 29.8 MB | 32.7 MB | 346.9 MB |
| SD image | 39.8 MB | 43.0 MB | 356.5 MB |

All three images share one kernel. It starts from the arm64 defconfig, turns off the SoC families, PCI, SATA, and ACPI that the i.MX93 lacks, and builds with `-Os`. The config is in `nix/pkgs/linux/package.nix`. Besides the store, the initramfs holds 2.2 MB of kernel modules and the 1.3 MB MixOS `init`. The SD image keeps its first 8 MiB for `flash.bin` and the U-Boot environment.

## LVGL versus WPE

| | LVGL | WPE |
| --- | --- | --- |
| App | 924 lines of C | 764 lines of TypeScript with React, and 620 lines of CSS |
| Runtime | LVGL 9.6, built into a 1.5 MB binary | WPE WebKit 2.54.3, 160 MB, with Mesa's llvmpipe, 247 MB |
| SD image | 43.0 MB | 356.5 MB |
| First Home frame after the kernel starts | 0.8 s | 5.1 s |
| CPU while tapping, as a share of one vCPU | 9.9% | 44.0% |
| CPU while idle on Home, as a share of one vCPU | 0.3% | 1.6% |

WPE WebKit can't draw to DRM on the CPU alone. Its DRM platform only displays GPU (DMA-BUF) buffers. The i.MX93 has no GPU, so WebKit composites through Mesa's llvmpipe, which emulates OpenGL on the CPU. This costs speed and size:

- **Slower.** On each boot, llvmpipe compiles its shaders through LLVM before the first Home frame, which takes about 3 s. While tapping, the compositor and llvmpipe's threads use 82% of the web image's CPU.
- **Larger.** llvmpipe brings LLVM into the image. libLLVM is 185 MB of `mesa-swrast`'s 247 MB, uncompressed.

The runtime figures are medians of 5 alternated boots of each image in QEMU, with 2 vCPUs and 2 GiB of RAM on an Apple M2 Max. The two apps' ranges do not overlap in any runtime row. The first Home frame is the earliest screen capture, taken every 0.2 s, after which Home stops changing. The time counts from U-Boot's `Starting kernel`, because the QEMU runners use a U-Boot built for QEMU that reads the FIT from host memory. CPU is the guest's busy time over 10 s, with 8 taps 1.2 s apart or idle on Home. QEMU runs on the Mac's cores, not the i.MX93's Cortex-A55 cores, so read these figures as a comparison of the two apps, not as board figures.
