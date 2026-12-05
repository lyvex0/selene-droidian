#!/usr/bin/env bash
set -euo pipefail

# Assemble an Android boot image v2 for selene using stock header values.
# Requires: magiskboot (preferred) or mkbootimg.
# Usage:
#   ./scripts/make-selene-bootimg.sh stock_boot.img Image.gz-dtb out_boot.img [ramdisk.cpio]

STOCK=${1:?stock boot.img}
KERNEL=${2:?kernel Image.gz-dtb}
OUT=${3:?output boot.img}
RAMDISK=${4:-}

work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT

if command -v magiskboot >/dev/null 2>&1; then
  cp "$STOCK" "$work/boot.img"
  (cd "$work" && magiskboot unpack -h boot.img >/dev/null)
  cp "$KERNEL" "$work/kernel"
  if [[ -n "$RAMDISK" ]]; then
    cp "$RAMDISK" "$work/ramdisk.cpio"
  fi
  (cd "$work" && magiskboot repack boot.img new.img >/dev/null)
  cp "$work/new.img" "$OUT"
  echo "Wrote $OUT"
  exit 0
fi

if ! command -v mkbootimg >/dev/null 2>&1; then
  echo "Need magiskboot or mkbootimg" >&2
  exit 2
fi

# Stock selene (MIUI 12.5.20 RKUMIXM) boot header v2 values:
# base=0x40000000 kernel_offset=0x00080000 ramdisk_offset=0x07c80000 tags_offset=0x0bc80000
# pagesize=2048 header_version=2 dtb_offset=0x0bc80000 dtb_size from stock
python3 - "$STOCK" "$KERNEL" "$OUT" "$RAMDISK" <<'PY'
import os,struct,subprocess,sys,tempfile
stock,kernel,out,ramdisk=sys.argv[1:5]
b=open(stock,'rb').read(4096)
fmt='<8s10I16s512s32s1024sI Q I I Q'
vals=list(struct.unpack(fmt,b[:struct.calcsize(fmt)]))
(_,kernel_size,kernel_addr,ramdisk_size,ramdisk_addr,second_size,second_addr,tags_addr,page_size,hdr_ver,os_ver,name,cmdline,id_,extra,recovery_dtbo_size,recovery_dtbo_offset,header_size,dtb_size,dtb_addr)=vals
base=kernel_addr-0x8000
def off(a): return a-base
cmd=cmdline.split(b'\x00',1)[0].decode()
extra_cmd=extra.split(b'\x00',1)[0].decode()
# extract ramdisk/dtb from stock if not provided
tmp=tempfile.mkdtemp()
def page(n): return ((n + page_size - 1)//page_size)*page_size
with open(stock,'rb') as f:
    f.seek(page_size) # kernel
    f.seek(page_size + page(kernel_size))
    ram=f.read(page(ramdisk_size))[:ramdisk_size]
    # second skipped (0)
    # recovery dtbo skipped
    f.seek(page_size + page(kernel_size) + page(ramdisk_size) + page(second_size) + page(recovery_dtbo_size))
    dtb=f.read(page(dtb_size))[:dtb_size]
ram_path=ramdisk or os.path.join(tmp,'ramdisk.cpio')
if not ramdisk:
    open(ram_path,'wb').write(ram)
dtb_path=os.path.join(tmp,'dtb')
open(dtb_path,'wb').write(dtb)
args=['mkbootimg','--kernel',kernel,'--ramdisk',ram_path,'--cmdline',cmd,
 '--base',hex(base),'--kernel_offset',hex(off(kernel_addr)),'--ramdisk_offset',hex(off(ramdisk_addr)),
 '--second_offset',hex(off(second_addr)),'--tags_offset',hex(off(tags_addr)),
 '--pagesize',str(page_size),'--header_version',str(hdr_ver),'--os_version',str(os_ver),
 '--dtb',dtb_path,'--dtb_offset',hex(off(dtb_addr)),'-o',out]
if extra_cmd: args[args.index('--cmdline')+1]=cmd + ' ' + extra_cmd
print(' '.join(args))
subprocess.check_call(args)
PY
