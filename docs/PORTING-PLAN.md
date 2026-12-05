# Porting plan (selene / MT6768 / R vendor)

## Confirmed device facts

- Redmi 10 2022 (`selene`, MT6768 / Helio G88)
- A/B slots, dynamic partitions (`super`)
- Unlocked bootloader
- Android 11 / MIUI 12.5.20.0.RKUMIXM vendor base (R)

## Reference port

Primary reference: **GwOS Droidian lancelot (MT6768, Halium 11)**
- https://gitlab.com/GwOS/droidian-lancelot
- https://gitlab.com/GwOS/droidian-lancelot/-/blob/main/docs/FIXES.md

Reusable from reference (with selene adjustments):
- `device/udev` rules (ion/mali/ashmem/camera nodes)
- audio policy + pulseaudio config
- bluebinder post-start workaround
- zram config
- EGL hide-exts shim (if needed)
- modem/ofono2mm workaround + modem-resync service
- firstboot identity + auto-grow rootfs
- installer `setup.sh` patch concept

## Selene-specific deltas vs lancelot

- lancelot: A-only, no dynamic partitions
- selene: **A/B + dynamic partitions (super)**

Must adapt:
- boot flashing target (slot-aware, `boot_a/boot_b` / fastboot slot)
- fstab / mount points / partition names for super logical partitions
- installer script (`setup.sh`) partition logic and image placement
- recovery/flash instructions (use selene TWRP or fastbootd as needed)

## Kernel (base: lyvex0/growl-kernel-2)

Source: https://github.com/lyvex0/growl-kernel-2

What to verify/add for Halium/Droidian:
- `CONFIG_DEVTMPFS=y`
- `CONFIG_DEVTMPFS_MOUNT=y`
- `CONFIG_SYSVIPC=y`
- namespaces (PID/NET/UTS/IPC/USER as needed)
- `CONFIG_FHANDLE=y` (currently disabled)
- `CONFIG_VT=y` / tty support as needed by userspace/debug
- binder/ashmem config compatible with halium lxc container
- keep Focaltech touchscreen support (selene 6GB variant)

Keep selene-specific device tree / panel / touch drivers intact.

## Boot image / packaging

Need to produce a Droidian-compatible boot image for selene:
- Based on stock boot header/dtb layout (A/B, boot v2/v3 as appropriate)
- cmdline: confirm from stock boot image; do **not** add `console=tty0` blindly (lancelot issue)
- include dtb/dtbo handling appropriate for selene
- flash to active slot

## Bring-up order

1. Build boot image (kernel) via CI
2. Minimal adaptation: udev (ion 0666), SSH/USB access, logs
3. Boot to shell/UI (phosh) with R vendor
4. Fix display/input/backlight if needed
5. Wi-Fi/BT/audio
6. Modem/SMS/calls/mobile data
7. Camera/sensors/GPS

## Risks / unknowns

- selene A/B + dynamic partitions install flow differs from lancelot
- vendor blob compatibility (R vendor MIUI 12.5.20) with Halium 11 userspace
- panel/touch/backlight differences vs other MT6768 devices
- modem slot config (single/dual SIM behavior)
