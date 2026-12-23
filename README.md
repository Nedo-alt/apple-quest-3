# Apple Quest 3

**Booting Apple's open-source Darwin/XNU stack on Meta Quest 3.**

> **Status:** Phase 0 — research and planning. Nothing boots on a Quest 3 yet.
> This repository holds the plan, the hardware and boot-chain notes, and the
> first read-only data-collection tools.

## What this project is

Apple Quest 3 is an experimental, community-run bring-up project. Its goal is to
find out whether Apple's **open-source XNU kernel** — the core used by macOS,
iOS, iPadOS and visionOS — can be booted on **Meta Quest 3** hardware, and how far
up the stack that can go.

This is **not** a visionOS port. visionOS is closed-source and tied to Apple's
M2 + R1 silicon. The realistic target is **Darwin** (XNU plus a Darwin user space)
on the Quest 3's Snapdragon XR2 Gen 2, following the approach proven by
[HakiOS](https://github.com/oosexgang/hakios-xnu-kernel), which boots Apple's
iPhone user space on Qualcomm phones.

## What "Apple on Quest 3" would look like

```
Meta Quest 3 hardware (Snapdragon XR2 Gen 2, 8 GB RAM, dual panels)
        │
        ├─ Meta bootloader / ABL (UEFI-based)
        │
        ├─ custom UEFI + loader (Mu-Silicium / OpenCore-style, RAM-only boot)
        │
        ├─ XNU kernel + HakiOS-style overlay + Quest 3 platform drivers
        │      display, clocks/PMIC, storage, buttons/touchpad, IMU,
        │      GPU (Adreno 740, freedreno/ir3)
        │
        └─ user space
              ├─ milestone 1: minimal own init/shell (no Apple binaries)
              ├─ milestone 2: Apple Darwin user space from an iPhone IPSW
              │      (launchd → SpringBoard on a 2D virtual panel)
              └─ stretch: small XR shell (panel reprojection, 3DoF head tracking)
```

## Goals

**Near-term (this repo)**
- Document Quest 3's hardware, partitions and boot chain from real device data.
- Decide whether the HakiOS loader/UEFI path can be brought to Quest 3.
- Build a safe, read-only evidence pack and a QEMU baseline with HakiOS.

**Stretch**
- Boot XNU on Quest 3 from RAM and print a log to the headset display or USB.
- Add the minimal drivers needed for a text console and input.
- Boot Apple's Darwin user space to SpringBoard as a flat panel in the headset.
- Optional custom shell with 3DoF head tracking and a virtual screen.

**Explicit non-goals (for now)**
- Booting visionOS itself.
- 6DoF SLAM, passthrough mixed reality, hand tracking, Touch Plus controller integration.
- Running the App Store or arbitrary iOS apps.
- Flashing or permanently modifying the Quest 3 — every boot is RAM-only and a
  reboot returns to Horizon OS.

## Why Quest 3 is interesting

- **Snapdragon XR2 Gen 2** — Snapdragon 8 Gen 2-class (SM8550 family) ARM64 SoC,
  which is where HakiOS's modern Qualcomm code already points.
- **Adreno 740 GPU** — mainline freedreno/ir3 lineage; HakiOS already does
  Metal-on-Adreno shader translation for Adreno 660-class GPUs.
- **Unlockable bootloader + fastboot + adb**, like the Android phones HakiOS targets.
- **8 GB RAM**, UFS storage.
- What is new compared with a phone: two high-refresh XR panels instead of one DSI
  panel, no touchscreen (touchpad/buttons), XR cameras and IMU, IR-tracked
  controllers, and Meta's boot slot / verified-boot setup.

## Repository layout

| Path | What's there |
|---|---|
| `README.md` | Project overview (this file) |
| `docs/ROADMAP.md` | Phased plan with the concrete first steps and exit criteria |
| `docs/QUEST3-HARDWARE.md` | Known specs, what to verify on-device, open unknowns |
| `docs/ARCHITECTURE.md` | Boot flow and layer mapping against HakiOS |
| `docs/FEASIBILITY.md` | Honest read of what is and is not possible |
| `docs/REFERENCES.md` | Prior art, tools, specs and docs |
| `tools/collect-device-info.sh` | Read-only adb/fastboot evidence collector |
| `CONTRIBUTING.md` | House rules for claims, files and pull requests |

## First steps (Phase 0)

1. Unlock the bootloader on a Quest 3, record the firmware/build, and capture
   `fastboot getvar all` (redact serial numbers before sharing).
2. Run `tools/collect-device-info.sh` over adb to capture properties,
   `/proc/cmdline`, CPU/SoC info, the block map and the device tree.
3. Decompile the device tree (`dtc -I dtb -O dts`) and map display, PMIC, UFS,
   buttons/touchpad, IMU and connectivity.
4. Reconstruct the boot chain: partition layout, slots, `boot`/`vendor_boot`/`dtbo`,
   `vbmeta`/AVB, and what ABL accepts through `fastboot boot`.
5. Build HakiOS in QEMU as a known-good baseline (`make qemu` plus its self-tests).
6. Draft the Quest 3 board/SoC package and the first RAM-only payload.

See `docs/ROADMAP.md` for exit criteria.

## Prior art

- **HakiOS** — Apple's XNU kernel and Darwin user space on Qualcomm Android phones:
  <https://github.com/oosexgang/hakios-xnu-kernel>
- Apple's XNU source: <https://github.com/apple-oss-distributions/xnu>
- Mu-Silicium, OpenCore, Mesa freedreno/ir3, `dtc` and more: see `docs/REFERENCES.md`.

## Ground rules

- **No Apple binaries, firmware, IPSWs or vendor firmware in this repo.** Users
  extract their own IPSW and vendor files locally.
- **No claims without evidence.** Tag every claim as *seen on hardware*, *runs in
  QEMU*, or *written only* — the same discipline HakiOS uses.
- **RAM-only first.** Any hardware test must be recoverable by rebooting to Horizon OS.
- **Not affiliated with Apple or Meta.** This is an independent research project.
  Project work is MIT-licensed; XNU patches are APSL 2.0.
