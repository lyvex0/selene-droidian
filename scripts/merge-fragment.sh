#!/usr/bin/env bash
set -euo pipefail

# Merge a Kconfig fragment into an existing .config (after defconfig).
# Usage: ./scripts/merge-fragment.sh <kernel_out_dir> <fragment> [<fragment2>...]
OUT=${1:?out dir}
shift
CFG="$OUT/.config"
[[ -f "$CFG" ]] || { echo "missing $CFG" >&2; exit 1; }

for frag in "$@"; do
  echo "[merge] $frag"
  while IFS= read -r line || [[ -n "$line" ]]; do
    [[ -z "$line" || "$line" == \#* && "$line" != "# CONFIG_"*" is not set" ]] && continue
    if [[ "$line" =~ ^(CONFIG_[A-Za-z0-9_]+)= ]]; then
      key="${BASH_REMATCH[1]}"
      sed -i "/^${key}=/d;/^# ${key} is not set/d" "$CFG"
      echo "$line" >> "$CFG"
    elif [[ "$line" =~ ^#\ (CONFIG_[A-Za-z0-9_]+)\ is\ not\ set$ ]]; then
      key="${BASH_REMATCH[1]}"
      sed -i "/^${key}=/d;/^# ${key} is not set/d" "$CFG"
      echo "$line" >> "$CFG"
    fi
  done < "$frag"
done
