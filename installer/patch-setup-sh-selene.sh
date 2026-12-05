#!/usr/bin/env bash
set -euo pipefail

# Patches official Droidian setup.sh for selene (A/B).
# This script is applied during image assembly in CI/local build.
# It makes the installer flash boot/dtbo/vbmeta to the current slot.

SETUP=${1:?usage: $0 setup.sh}
python3 - "$SETUP" <<'PY'
import sys,re,pathlib
p=pathlib.Path(sys.argv[1])
s=p.read_text()

# 1) detect slot suffix
if 'SLOT_SUFFIX' not in s:
    s=s.replace('info "Detecting device"', '''info "Detecting device"
SLOT_SUFFIX=$(getprop ro.boot.slot_suffix 2>/dev/null || true)
if [ -z "$SLOT_SUFFIX" ]; then
  # fallback for recovery envs
  SLOT_SUFFIX=$(getprop ro.boot.slot 2>/dev/null || true)
  [ -n "$SLOT_SUFFIX" ] && SLOT_SUFFIX="_${SLOT_SUFFIX}"
fi
info "Target slot: ${SLOT_SUFFIX:-<none>}"''')

# 2) generic helper to resolve slotted partition name
if 'resolve_slot_part()' not in s:
    helper = r'''
resolve_slot_part() {
  # $1 = base name (boot/dtbo/vbmeta)
  local base="$1"
  if [ -n "$SLOT_SUFFIX" ] && [ -e "/dev/block/by-name/${base}${SLOT_SUFFIX}" ]; then
    echo "/dev/block/by-name/${base}${SLOT_SUFFIX}"
    return 0
  fi
  if [ -e "/dev/block/by-name/${base}" ]; then
    echo "/dev/block/by-name/${base}"
    return 0
  fi
  return 1
}
'''
    s=s.replace('info "Detecting device"', helper + 'info "Detecting device"',1)

# 3) replace hardcoded /dev/block/by-name/boot
s=s.replace('BOOT_PARTITION="/dev/block/by-name/boot"', 'BOOT_PARTITION="$(resolve_slot_part boot || true)"')
# 4) flash dtbo/vbmeta to matching slot when present
old='flash_image "$IMAGE_DIR/boot.img" "$BOOT_PARTITION"'
if 'flash_image "$IMAGE_DIR/dtbo.img"' not in s:
    s=s.replace(old, old + r'''

DTBO_PARTITION="$(resolve_slot_part dtbo || true)"
if [ -n "$DTBO_PARTITION" ] && [ -e "$IMAGE_DIR/dtbo.img" ]; then
  info "Flashing dtbo.img to $DTBO_PARTITION"
  flash_image "$IMAGE_DIR/dtbo.img" "$DTBO_PARTITION"
fi

VBMETA_PARTITION="$(resolve_slot_part vbmeta || true)"
if [ -n "$VBMETA_PARTITION" ] && [ -e "$IMAGE_DIR/vbmeta.img" ]; then
  info "Flashing vbmeta.img to $VBMETA_PARTITION"
  flash_image "$IMAGE_DIR/vbmeta.img" "$VBMETA_PARTITION"
fi
''')

p.write_text(s)
print('patched', p)
PY
