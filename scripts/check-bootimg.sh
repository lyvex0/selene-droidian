#!/usr/bin/env bash
set -euo pipefail

# Placeholder helper: extract/check stock boot image info on Linux.
# Usage: ./scripts/check-bootimg.sh path/to/boot.img
# Requires: magiskboot or unpack_bootimg+avbtool (not included).

IMG=${1:?usage: $0 boot.img}
if command -v magiskboot >/dev/null 2>&1; then
  mkdir -p /tmp/bootimg-check
  cp "$IMG" /tmp/bootimg-check/boot.img
  cd /tmp/bootimg-check
  magiskboot unpack -h boot.img
  exit 0
fi

echo "Install magiskboot to inspect boot image header/cmdline." >&2
exit 2
