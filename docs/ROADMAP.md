# Roadmap

Phases are ordered so that every hardware step is reversible and each phase ends
with a verifiable artifact. Nothing in Phase 0–2 writes to Quest 3 storage.

Legend for claims and tasks: `[HW]` seen on a physical Quest 3, `[QEMU]` verified
in QEMU, `[DOC]` written or documented only.

## Phase 0 — Reconnaissance (current)

Goal: understand the device before touching anything.

- [ ] Unlock the bootloader on the test Quest 3; record software build, SoC and
      bootloader versions (redact serials in shared logs).
- [ ] `adb shell getprop` and `fastboot getvar all`; document partition names,
      slot layout (`_a`/`_b`), `boot`, `init_boot`, `vendor_boot`, `dtbo`, `vbmeta`.
- [ ] Pull `/proc/cmdline`, `/proc/bootconfig`, `/sys/firmware/fdt`; decompile the
      device tree with `dtc`.
- [ ] Identify SoC (`ro.soc.model`, `ro.board.platform`), GPU, PMIC, display
      controller, UFS, touchpad/buttons, IMU, Wi-Fi/BT, cameras from props/sysfs.
- [ ] Confirm how ABL handles `fastboot boot <img>` on this firmware, and whether
      a Mu-Silicium or OpenCore/OpenDuet UEFI payload could be chainloaded.
- [ ] Record the exact recovery path back to Horizon OS.

Exit criteria: `docs/QUEST3-HARDWARE.md` has no "to verify" rows for the boot
chain and core peripherals; the partition map and boot flow are documented from
real device output.

## Phase 1 — QEMU baseline `[QEMU]`

Goal: a known-good reference stack on the host.

- [ ] Clone HakiOS, fetch Apple's XNU source at the pinned version, build with LLVM.
- [ ] Run `make kernel-check` and `make qemu`; confirm kernel self-tests pass.
- [ ] Build a minimal own userland root and confirm the shell boots under QEMU.
- [ ] Write down every tool and input the HakiOS build needs (IPSW not required
      for the QEMU minimal target).

Exit criteria: QEMU boots the HakiOS kernel and own shell with zero failed tests.

## Phase 2 — First light on Quest 3 hardware `[HW]`

Goal: get any code we built to execute on the headset without bricking risk.

- [ ] Create a Quest 3 board/SoC package from the device tree (HakiOS
      `tools/boards.py new NAME --soc SOC --dts phone.dts` as the model).
- [ ] Adapt UEFI/loader for the Quest 3 firmware; RAM-only boot path.
- [ ] Get loader output over USB and/or the headset framebuffer.
- [ ] Boot the bringup kernel image and return cleanly to the loader on panic.

Exit criteria: a "hello from XNU" log appears on the Quest 3, and a reboot returns
to Horizon OS with nothing modified on disk.

## Phase 3 — Platform drivers `[HW]`

Goal: enough hardware to be a usable text console on the headset.

- [ ] Clocks, RPMh/PMIC, UFS or UEFI-backed storage, thermal/battery.
- [ ] Single display panel scanout first (one eye), then both panels.
- [ ] Buttons, touchpad, IMU at the polled level.
- [ ] Wi-Fi/BT only after the console works.

Exit criteria: kernel shell runs on the headset display with working input.

## Phase 4 — GPU and Metal on Adreno `[HW]`

Goal: reuse HakiOS's Arcturus/Mesa AIR→NIR→ir3 stack for Adreno 740.

- [ ] Adreno 740 GPU bring-up, TrustZone/zap shader, IOKit `BoardGPU` service.
- [ ] Measure which shader functions CoreAnimation needs; close tile-memory gaps.
- [ ] Validate Metal discovery in the Darwin user space milestone.

Exit criteria: CoreAnimation Metal renderer draws the lock screen without panics.

## Phase 5 — Darwin user space `[HW]`

Goal: Apple's own user space on the Quest 3.

- [ ] Obtain a matching iPhone IPSW locally; extract rootfs/cryptex/dyld cache.
- [ ] Patch/re-sign locally (`pacstrip`-style pointer-auth handling, FIPS HMAC
      rewrite, APFS image assembly) — none of these files are committed.
- [ ] Boot `launchd` and reach `SpringBoard` as a flat panel.

Exit criteria: SpringBoard home screen visible in the headset.

## Phase 6 — Headset shell (stretch)

- [ ] Present the Darwin framebuffer as a virtual screen in VR.
- [ ] 3DoF head tracking using the Quest 3 IMU.
- [ ] Optional: controller/touchpad input mapping.

## Explicit non-goals for v1

- visionOS boot.
- 6DoF SLAM, passthrough MR, hand tracking, Touch Plus controllers.
- App Store / arbitrary iOS app compatibility.
- Permanent install or replacing Horizon OS.
