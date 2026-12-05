# Stock boot image (selene, MIUI V12.5.20.0.RKUMIXM, Android 11)

Source: `boot.img` from `selene_global_images_V12.5.20.0.RKUMIXM_20220815.0000.00_11.0_global`

- header_version: 2
- page_size: 2048
- base: 0x40000000
- kernel_addr: 0x40080000 (offset 0x00080000)
- ramdisk_addr: 0x47c80000 (offset 0x07c80000)
- tags_addr: 0x4bc80000 (offset 0x0bc80000)
- dtb_addr: 0x4bc80000 (offset 0x0bc80000)
- dtb_size: 136787
- cmdline: `bootopt=64S3,32N2,64N2`
- os_version: 11.0 (RKUMIXM / 2022-08 patch level as encoded)
- no recovery_dtbo / no second

Notes:
- Device is A/B (`boot_a`/`boot_b`, `dtbo_a`/`dtbo_b`, ...).
- Super is dynamic; vendor stays on R (MIUI 12.5.20).
- For Droidian/Halium boot images, keep cmdline compatible and avoid adding `console=tty0` blindly (see lancelot reference).
