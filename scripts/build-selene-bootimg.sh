#!/usr/bin/env bash
set -euo pipefail

# Build selene boot.img (Android bootimg v2) from kernel + ramdisk.
# Uses stock selene header values (MIUI V12.5.20.0.RKUMIXM).
#
# Usage:
#   scripts/build-selene-bootimg.sh \
#     --kernel out/arch/arm64/boot/Image.gz-dtb \
#     --ramdisk halium-initramfs.cpio.gz \
#     --out out/boot-halium-selene.img \
#     [--dtb out/arch/arm64/boot/dts/mediatek/mt6768.dtb] \
#     [--cmdline "..."] \
#     [--mkbootimg /path/to/mkbootimg]

KERNEL=""
RAMDISK=""
OUT=""
DTB=""
CMDLINE="bootopt=64S3,32N2,64N2"
MKBOOTIMG="mkbootimg"

while [[ $# -gt 0 ]]; do
  case "$1" in
    --kernel) KERNEL="$2"; shift 2;;
    --ramdisk) RAMDISK="$2"; shift 2;;
    --out) OUT="$2"; shift 2;;
    --dtb) DTB="$2"; shift 2;;
    --cmdline) CMDLINE="$2"; shift 2;;
    --mkbootimg) MKBOOTIMG="$2"; shift 2;;
    *) echo "unknown arg: $1" >&2; exit 2;;
  esac
done

[[ -n "$KERNEL" && -n "$RAMDISK" && -n "$OUT" ]] || {
  echo "Usage: $0 --kernel Image.gz-dtb --ramdisk ramdisk.cpio.gz --out boot.img [--dtb foo.dtb] [--cmdline '...']" >&2
  exit 2
}
[[ -f "$KERNEL" ]] || { echo "kernel not found: $KERNEL" >&2; exit 1; }
[[ -f "$RAMDISK" ]] || { echo "ramdisk not found: $RAMDISK" >&2; exit 1; }

mkdir -p "$(dirname "$OUT")"

# Stock selene header values (see docs/STOCK-BOOT.md)
BASE=0x40000000
KERNEL_OFFSET=0x00080000
RAMDISK_OFFSET=0x07c80000
TAGS_OFFSET=0x0bc80000
DTB_OFFSET=0x0bc80000
PAGESIZE=2048
HEADER_VERSION=2
OS_VERSION=11.0.0
OS_PATCH_LEVEL=2022-08

args=(
  --kernel "$KERNEL"
  --ramdisk "$RAMDISK"
  --cmdline "$CMDLINE"
  --base "$BASE"
  --kernel_offset "$KERNEL_OFFSET"
  --ramdisk_offset "$RAMDISK_OFFSET"
  --second_offset 0x00000000
  --tags_offset "$TAGS_OFFSET"
  --pagesize "$PAGESIZE"
  --header_version "$HEADER_VERSION"
  --os_version "$OS_VERSION"
  --os_patch_level "$OS_PATCH_LEVEL"
  --dtb_offset "$DTB_OFFSET"
  --output "$OUT"
)

if [[ -n "$DTB" ]]; then
  [[ -f "$DTB" ]] || { echo "dtb not found: $DTB" >&2; exit 1; }
  args+=(--dtb "$DTB")
fi

echo "+ $MKBOOTIMG ${args[*]}"
# shellcheck disable=SC2086
if [[ "$MKBOOTIMG" == *" "* ]]; then
  # split command+args (e.g. "python3 /tmp/mkbootimg/mkbootimg.py")
  read -r -a MKBOOTIMG_ARR <<< "$MKBOOTIMG"
  "${MKBOOTIMG_ARR[@]}" "${args[@]}"
else
  "$MKBOOTIMG" "${args[@]}"
fi
echo "Wrote $OUT"
