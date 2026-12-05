#!/usr/bin/env bash
set -euo pipefail

# Selene installer adaptation for Droidian zip (A/B + dynamic partitions).
# Intended to be applied/reviewed against the official Droidian installer setup.sh.
# This is a TEMPLATE patch stub; verify on-device.

cat <<'NOTE'
Selene differences vs lancelot reference:
- A/B slots: boot/dtbo/vbmeta are slotted (boot_a/boot_b etc). Flash to target slot.
- Dynamic partitions: super contains logical partitions; do not dd vendor/system blindly.
- Keep MIUI R vendor. Do not flash vendor from image.

Recommended manual first-boot install (safe):
1. fastboot --set-active=a (or keep current)
2. fastboot flash boot_a boot-halium-selene.img
3. fastboot flash dtbo_a dtbo.img (if needed)
4. fastboot flash vbmeta_a vbmeta.img --disable-verity --disable-verification (TEST ONLY)
5. boot TWRP and push rootfs.img to /data/rootfs.img, or use Droidian installer adapted for selene

Installer TODO:
- detect current slot via getprop ro.boot.slot_suffix / fastboot getvar current-slot
- flash boot to boot$SLOT, dtbo to dtbo$SLOT, vbmeta to vbmeta$SLOT
- place rootfs.img into /data (userdata) and resize (auto-grow service handles later)
NOTE
