# Build halium boot image (selene)

This repo now has a **skeleton** for building a selene boot image.

## What CI produces

- `build-halium-boot.yml`  
  Builds `Image.gz-dtb` from `lyvex0/growl-kernel-2` with `kernel/halium.fragment` merged into `selene_defconfig`.
- `build-halium-bootimg.yml`  
  Downloads the kernel artifact and packs `boot-halium-selene.img` (Android boot image v2) using selene stock header values.

## Important limitation

`build-halium-bootimg.yml` needs a **real Halium initramfs** (`halium-initramfs.cpio.gz` for arm64 / halium-11).  
If you run it without `halium_initramfs_url`, it creates a **placeholder ramdisk** that is **NOT bootable**.

You must provide a real initramfs URL/input from a trusted Halium/Droidian build.

## Stock header values used (selene)

See `docs/STOCK-BOOT.md`.

- boot header v2, page size 2048
- base 0x40000000
- kernel offset 0x00080000
- ramdisk offset 0x07c80000
- tags offset 0x0bc80000
- dtb offset 0x0bc80000
- cmdline: `bootopt=64S3,32N2,64N2`

## Local repack example

```bash
scripts/build-selene-bootimg.sh \
  --kernel Image.gz-dtb \
  --ramdisk halium-initramfs.cpio.gz \
  --out boot-halium-selene.img
```

## Safe test (do NOT erase MIUI boot yet)

```bash
fastboot getvar current-slot
fastboot boot boot-halium-selene.img
```

Or flash to inactive slot only after you are sure:

```bash
fastboot flash boot_b boot-halium-selene.img
fastboot --set-active=b
```

Vendor must remain MIUI R (`V12.5.20.0.RKUMIXM`).
