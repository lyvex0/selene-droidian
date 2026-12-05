# Selene adaptation notes

Based on GwOS lancelot (MT6768, Halium 11) fixes:
https://gitlab.com/GwOS/droidian-lancelot/-/blob/main/docs/FIXES.md

## Included (template, validate on selene)

- `etc/udev/rules.d/71-selene.rules` - ion/mali/ashmem/ccci_aud permissions
- `etc/udev/rules.d/72-selene-camera.rules` - placeholder for MTK camera nodes
- `etc/ofono/binder.conf` - ofono/ril binder slot config (single-slot default for selene bring-up)
- `etc/systemd/system/bluebinder.service.d/99-post-nonfatal.conf` - ignore bluebinder post script failure
- `etc/pulse/arm_droid_card_custom.pa` - PulseAudio MTK/Halium card hook
- `etc/systemd/zram-generator.conf` - zram config (lz4 for 4.14 kernels)

## Not included yet (need porting/testing)

- audio_policy_configuration.xml (copy from selene vendor and adapt)
- phosh/egl shim drop-in
- camera trust-store workaround
- modem-resync service
- auto-grow rootfs / firstboot identity scripts
- installer/setup.sh patch for A/B + super

## Selene differences from lancelot

- A/B slots (`boot_a/boot_b`, `dtbo_a/b`, ...)
- Dynamic partitions (`super`)
- Different panel/touch/camera/sensor nodes than lancelot
- SIM slot/RIL behavior must be verified on selene
