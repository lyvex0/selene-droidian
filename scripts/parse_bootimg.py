import struct
p=r"D:\selene\selene_global_images_V12.5.20.0.RKUMIXM_20220815.0000.00_11.0_global\images\boot.img"
b=open(p,'rb').read(4096)
# boot_img_hdr_v2 layout (android)
# uint8 magic[8]; uint32 kernel_size; uint32 kernel_addr; uint32 ramdisk_size; uint32 ramdisk_addr;
# uint32 second_size; uint32 second_addr; uint32 tags_addr; uint32 page_size; uint32 header_version;
# uint32 os_version; uint8 name[16]; uint8 cmdline[512]; uint8 id[32]; uint8 extra_cmdline[1024];
# uint32 recovery_dtbo_size; uint64 recovery_dtbo_offset; uint32 header_size;
# uint32 dtb_size; uint64 dtb_addr;
fmt='<8s10I16s512s32s1024sI Q I I Q'
vals=struct.unpack(fmt, b[:struct.calcsize(fmt)])
names=['magic','kernel_size','kernel_addr','ramdisk_size','ramdisk_addr','second_size','second_addr','tags_addr','page_size','header_version','os_version','name','cmdline','id','extra_cmdline','recovery_dtbo_size','recovery_dtbo_offset','header_size','dtb_size','dtb_addr']
for n,v in zip(names,vals):
    if isinstance(v, bytes):
        v=v.split(b'\x00',1)[0]
    if n.endswith('_addr') or n=='tags_addr':
        print(n, hex(v))
    else:
        print(n, v)
