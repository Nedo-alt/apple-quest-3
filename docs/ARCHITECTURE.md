# Architecture

This document maps the HakiOS approach (XNU + Darwin user space on Qualcomm
phones) onto Quest 3. It is a plan, not a description of working code.

## Layers

```
┌──────────────────────────────────────────────────────────────┐
│ Optional XR shell: virtual panel presentation, 3DoF IMU     │  Ours (stretch)
├──────────────────────────────────────────────────────────────┤
│ Darwin user space (Apple, from local IPSW)                   │  Apple
│ launchd, SpringBoard, backboardd, CoreAnimation, frameworks  │
│ or: minimal own init/shell (Phase 1–2)                       │  Ours
├──────────────────────────────────────────────────────────────┤
│ Injected compat libs (activation, display mode, backlight)   │  Ours
├──────────────────────────────────────────────────────────────┤
│ XNU kernel (Apple source) + HakiOS overlay/patches           │  Apple + Ours
│ IOKit stand-ins: platform expert, IOSurface,                 │
│ IOMobileFramebuffer, AppleKeyStore, AMFI, crypto, APFS/ramfs │  Ours
├──────────────────────────────────────────────────────────────┤
│ Quest 3 board/SoC package + drivers: display, GPU, PMIC,     │  Ours
│ clocks, storage, buttons/touchpad, IMU, Wi-Fi/BT            │
├──────────────────────────────────────────────────────────────┤
│ UEFI + loader (Mu-Silicium / OpenCore-style), RAM-only boot  │  Ours
├──────────────────────────────────────────────────────────────┤
│ Meta bootloader / ABL (UEFI-based) + Horizon OS partitions   │  Meta
├──────────────────────────────────────────────────────────────┤
│ Snapdragon XR2 Gen 2 + Adreno 740 + XR peripherals           │  Hardware
└──────────────────────────────────────────────────────────────┘
```

## Boot flow (target)

1. Unlocked Quest 3 receives a payload over USB with `fastboot boot` (nothing is
   flashed).
2. A UEFI environment (Mu-Silicium or OpenCore/OpenDuet port) starts.
3. `loader.efi` identifies the board, builds an Apple-format device tree and boot
   arguments, loads the kernel and RAM images, and jumps to XNU.
4. XNU starts only the drivers enabled by that board's boot args; root and `/var`
   live in RAM.
5. On panic or exit the kernel returns to the loader with logs; a reboot brings
   Horizon OS back.

## Key HakiOS mechanisms worth reusing

- **Per-device packages**: board/SoC DTS describes registers, pins, PMIC, clocks,
  RPMh, PSCI; the kernel stays board-agnostic and drivers are gated by boot args.
- **RAM-only boot**: image staged through the loader; reboot restores Android.
- **Closed-component stand-ins**: platform expert, IOSurface,
  IOMobileFramebuffer, AppleKeyStore, AMFI/code-signing policy, crypto, in-tree
  APFS read plus ramfs for `/var`.
- **User space from a local IPSW**: `pacstrip` handles pointer-authentication
  instructions on cores without PAC, FIPS HMAC values are rewritten, and images
  are assembled from the extracted rootfs/dyld cache — nothing Apple-owned is
  committed.
- **Metal on Adreno**: Mesa-based AIR → NIR → ir3 shader path plus an
  `_MTLDevice` plugin (`BoardGPU`/Arcturus) so CoreAnimation's Metal renderer runs
  on Adreno.

## Quest 3 deltas from the HakiOS reference phone (POCO X5 Pro, SM7325)

| Area | HakiOS reference | Quest 3 | Impact |
|---|---|---|---|
| SoC | Snapdragon 780G (SM7325) | XR2 Gen 2 (SM8550 family) | Newer EPSS/SPMI v7-style paths; board package needed |
| GPU | Adreno 642/660 | Adreno 740 | New GPU profile, same ir3 family |
| Display | One phone panel | Two XR panels, 90/120 Hz | Dual scanout and timing work |
| Input | Touchscreen | Touchpad + buttons + controllers | New input drivers |
| Sensors | Phone IMU | IMU + 4 IR + 2 RGB cameras + depth | Start with polled IMU; SLAM is stretch |
| Boot medium | Phone UEFI + fastboot | Quest ABL + fastboot | Must verify `fastboot boot` and UEFI chainload |
| User space | iPhone iOS 26/27 IPSW | Same idea | Pick an XNU-matching IPSW; adapt hooks |

## Non-goals in this architecture

visionOS frameworks (RealityKit, R1 sensor fusion), 6DoF SLAM, passthrough,
hand tracking, and the App Store stack are not part of this architecture until
the flat-panel Darwin milestone works.
