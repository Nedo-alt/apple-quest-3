# Feasibility

An honest assessment of what is possible, what is unlikely, and what is not on
the table. Claims about HakiOS below come from its public repository and docs
and are self-reported by that project.

## What HakiOS has already shown (phones)

- Apple's real XNU kernel (`xnu-12377.121.6`, Darwin 26/27) builds and boots
  natively on a Snapdragon 780G phone (POCO X5 Pro) and in QEMU.
- Apple's Darwin user space from an iPhone IPSW reaches SpringBoard's home
  screen on that phone (software-rendered in the default config).
- The Metal-on-Adreno stack has drawn the lock screen, home screen, widgets and
  Settings on the phone, with documented gaps: tile-memory kernels unsupported,
  a fraction of shader functions refused, app open/close at 12–20 fps, and heat
  around 69 °C needing thermal caps.
- Boot is RAM-only; reboot returns to Android. The default config ships `gpu=0`.
- Camera, Wi-Fi, Bluetooth, modem, audio, touch, sensors, haptics and UFS drivers
  exist, some only host-tested or QEMU-tested, not all seen on hardware.
- Full boot needs a locally extracted iPhone IPSW and Apple device-tree identity;
  neither is redistributed. An unpublished team tree is noted as a gap for a
  clean-checkout boot.

## What transfers to Quest 3

- The general method: patched XNU + closed-component stand-ins + per-device DTS
  packages + RAM-only boot through a UEFI loader.
- Modern Qualcomm code paths: SPMI v7 covers SM8550-class PMICs, EPSS covers
  newer CPU frequency control, and the Adreno ir3 shader compiler covers the
  Adreno 740 family.
- The QEMU `virt` target as a baseline that needs no Apple user space.

## What is genuinely new on Quest 3

1. **Boot chain.** HakiOS relies on fastboot plus a phone UEFI (Mu-Silicium or a
   ported U-Boot). Quest 3 uses Meta's ABL; whether `fastboot boot` accepts our
   payload and whether any UEFI can chainload is unverified.
2. **Dual panel display.** HakiOS targets one phone DSI panel; Quest 3 drives
   two high-refresh panels.
3. **GPU profile.** Adreno 740 needs its own profile and zap shader load path.
4. **Input and sensors.** No touchscreen; touchpad, buttons, IMU, XR cameras.
   Only polled buttons/touchpad/IMU are plausible for v1.
5. **No accessible serial console (likely).** Logs must go over USB or the
   framebuffer.
6. **User-space build matching.** Picking an IPSW that matches the pinned XNU
   version and adapting build-specific hooks.

## What is realistic, stage by stage

| Milestone | Likelihood | Notes |
|---|---|---|
| HakiOS kernel boots in QEMU on our host | High | Baseline, no hardware risk |
| XNU runs on Quest 3 with a log to USB/framebuffer | Medium | Depends on boot-chain findings |
| Kernel console on the headset display with input | Medium-low | Needs display + input drivers |
| Darwin user space to SpringBoard as a flat panel | Low-medium | Needs GPU path plus user-space porting |
| 3DoF virtual screen shell | Low | Stretch after SpringBoard works |
| visionOS boots on Quest 3 | Very low / not now | See below |

## Why not visionOS

- visionOS is closed-source, ships only for Vision Pro, and expects Apple's
  M2 + R1 platform, Apple GPU/ISP/camera stacks and iBoot.
- No visionOS user space has been made bootable on third-party hardware.
- Apple Quest 3 therefore aims at Darwin: the open-source kernel plus a Darwin
  user space. That is what HakiOS proved is feasible in principle.

## Main risks

- **Bricking**: mitigated by RAM-only boots; confirm recovery path first.
- **Boot-chain blockers**: ABL may reject unsigned or oversized payloads.
- **Proprietary drivers**: display, GPU zap shader, PMICs, UFS PHY, sensors.
- **Time**: phone bring-up took a team months of full-time work.
- **Legal**: Apple IPSW user space is Apple's copyrighted material; keep it local
  and do not redistribute it in this repo.
- **Hardware cost**: a bootloader-unlocked Quest 3 and a willingness to tinker.
