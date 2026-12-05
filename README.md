# selene-droidian (WIP)

Droidian porting workspace for **Xiaomi Redmi 10 2022 (selene / 22011119UY family, MT6768)** using an **Android 11 (R) vendor** (MIUI 12.5.20.0.RKUMIXM).

## Device (confirmed via fastboot)

- Product: `selene`
- SoC: MediaTek MT6768 (Helio G88)
- Bootloader: unlocked
- Slots: A/B (`current-slot: a`)
- Dynamic partitions: `super` (~8.6 GB)
- Base vendor: MIUI 12.5.20.0.RKUMIXM (Android 11 / R)

## Goal

Build and boot Droidian (Halium 11 based) on selene while keeping the **R vendor**.

Planned deliverables:
- Halium/Droidian-compatible boot image (`boot.img`) built from kernel source
- Droidian adaptation package/config for selene
- Flashable installer zip (rootfs + boot + adaptation)

## Status

Early bring-up scaffold. No bootable image yet.

## Key references

- Working MT6768 Droidian reference (lancelot, Halium 11): https://gitlab.com/GwOS/droidian-lancelot
  - Build notes: https://gitlab.com/GwOS/droidian-lancelot/-/blob/main/docs/BUILD.md
  - Fixes (MTK/Droidian): https://gitlab.com/GwOS/droidian-lancelot/-/blob/main/docs/FIXES.md
- Kernel source (selene, used as base): https://github.com/lyvex0/growl-kernel-2
- Selene device tree (R/lineage-20 era): https://github.com/mt6768-vAB-dev/android_device_xiaomi_selene
- Selene vendor tree/blobs: https://github.com/mt6768-vAB-dev/android_vendor_xiaomi_selene
- Selene device tree (hasan6034): https://github.com/hasan6034/android_device_xiaomi_selene
- Stock R firmware used as vendor base: `selene_global_images_V12.5.20.0.RKUMIXM_20220815.0000.00_11.0_global`

## Repo layout

- `docs/` - porting notes and build plan
- `adaptation/` - selene-specific Droidian adaptation files (overlay/config)
- `scripts/` - helper scripts
- `.github/workflows/` - CI builds

## Important selene-specific notes

- **A/B + dynamic partitions** (unlike lancelot reference which is A-only/non-super). Installer/boot/fstab logic must be adapted.
- Keep **R vendor** (do not mix S vendor).
- Touchscreen: Focaltech variant (6GB) support must be preserved in kernel.
- Start with the MTK fixes from the lancelot port (ion/udev, binder/audio/camera/bluebinder/modem quirks).

## License

This repository contains original notes/configuration scaffolding. Upstream components keep their own licenses.
