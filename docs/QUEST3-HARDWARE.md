# Quest 3 hardware notes

Status: **Phase 0 draft.** Rows marked *to verify* must be confirmed from real
device output before being treated as fact. Do not publish serial numbers.

## Reported platform specs

| Item | Value | Status |
|---|---|---|
| SoC | Snapdragon XR2 Gen 2 (Snapdragon 8 Gen 2-class, SM8550 family) | reported — verify `ro.soc.model`, `ro.board.platform` |
| CPU | 8-core ARM64, Cortex-X3/A715/A710/A510-class mix | reported |
| GPU | Adreno 740, freedreno/ir3 lineage | reported — verify from dmesg/firmware |
| RAM | 8 GB | reported |
| Storage | 128 GB / 512 GB UFS | reported |
| Displays | 2 × 2064×2208 LCD per eye, 90/120 Hz | reported — verify panel topology in DTS |
| Input | Touchpad, volume/power buttons, Touch Plus controllers | reported |
| Tracking | 4 IR cameras + 2 RGB passthrough cameras + depth sensor, IMU | reported |
| OS | Horizon OS (Android/AOSP-based) with AB slots | reported |
| Host interface | USB-C: adb (developer mode), fastboot | to verify per firmware |

## What Phase 0 must collect from the device

- [ ] `getprop` full dump (redact serials): build fingerprint, `ro.soc.*`,
      `ro.board.platform`, `ro.boot.slot_suffix`, `ro.boot.verifiedbootstate`,
      `ro.boot.flash.locked`.
- [ ] `/proc/cmdline` and `/proc/bootconfig` — kernel arguments, panel selection,
      memory layout, boot mode.
- [ ] Partition table: `ls -l /dev/block/by-name` (and `by-path`), block sizes.
      Expected names to look for: `boot_a/b`, `init_boot_a/b`, `vendor_boot_a/b`,
      `dtbo_a/b`, `vbmeta_a/b`, `super`, `userdata`, `metadata`.
- [ ] Device tree: `/sys/firmware/fdt` or dtbo; decompile with
      `dtc -I dtb -O dts -o quest3.dts fdt.dtb`.
- [ ] Display: DSI/DP controller nodes, panel nodes, clock and regulator supply.
- [ ] PMIC/RPMh: SPMI arbiter version (v7 expected for SM8550-class), RPMh
      addresses, regulators.
- [ ] Storage: UFS host node, PHY, clock and power supplies.
- [ ] Input: touchpad controller (I2C/SPI), buttons, PMIC PON/volume nodes.
- [ ] Sensors: IMU part number and bus, camera count and bus, Wi-Fi/BT chip.
- [ ] Boot chain: what image header version `boot.img` uses, whether `vbmeta`
      enforces verification with an unlocked bootloader, what `fastboot boot`
      accepts (kernel/ramdisk size limit).
- [ ] Fastboot variables: `fastboot getvar all`.

## Open questions

1. Which exact XR2 Gen 2 SKU / `ro.board.platform` string is used, and which
   HakiOS SoC file is the closest starting point (SM8550)?
2. Does ABL on Quest 3 allow booting an arbitrary `boot.img` via
   `fastboot boot`, and what is the size cap?
3. Can a Mu-Silicium-style UEFI or OpenCore/OpenDuet payload be chainloaded from
   the Quest 3 bootloader?
4. How are the two eye panels wired — two DSI links, one DSI with split, or DP?
   What does ADF/DRM report in `/sys/class/drm`?
5. Which Adreno 740 firmware/zap shader is present in the vendor partition, and
   can it be loaded without Meta signatures?
6. What IMU is fitted and on which bus? Is there a simple polled path to 3DoF?
7. Is there any accessible UART or early log path, or is USB/framebuffer the only
   output?
8. What does an unlocked bootloader change for verified boot and OTA updates?
