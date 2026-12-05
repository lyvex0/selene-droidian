# Build halium boot image (selene)

This repo now has a **skeleton** for building a selene boot image.

## What CI produces

- `build-halium-boot.yml`  
  Builds `Image.gz-dtb` from `lyvex0/growl-kernel-2` with `kernel/halium.fragment` merged into `selene_defconfig`.
- `build-halium-bootimg.yml`  
  Downloads the kernel artifact and packs `boot-halium-selene.img` (Android boot image v2) using selene stock header values.
  It can also download an official Droidian rootfs zip and produce an **installer skeleton zip** with a patched `setup.sh` for A/B.

## Important limitation

`build-halium-bootimg.yml` needs a **real Halium initramfs** (`initrd`/cpio.gz) suitable for selene (Halium 11 / Android 11 / dynamic partitions).

Default URL is set to Halium `initramfs-tools-halium` release asset:
- `https://github.com/Halium/initramfs-tools-halium/releases/download/dynparts-lvm/initrd.img-touch-arm64`

This is a **best-effort default, not verified on selene**. If boot fails, provide a known-good initramfs URL (e.g. from a working Halium 11 Droidian port).

## Default Droidian base (found)

- `droidian-OFFICIAL-phosh-phone-rootfs-api30-arm64-24_20220804.zip`
- URL: `https://github.com/droidian-images/droidian/releases/download/droidian%2Fbookworm%2F24/droidian-OFFICIAL-phosh-phone-rootfs-api30-arm64-24_20220804.zip`

## Stock header values used (selene)

See `docs/STOCK-BOOT.md`.

- boot header v2, page size 2048
- base 0x40000000
- kernel offset 0x00080000
- ramdisk offset 0x07c80000
- tags offset 0x0bc80000
- dtb offset 0x0bc80000
- cmdline: `bootopt=64S3,32N2,64N2`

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
