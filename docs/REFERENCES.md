# References

## Prior art

- **HakiOS — XNU kernel on Qualcomm Android phones**
  <https://github.com/oosexgang/hakios-xnu-kernel>
  - Docs of interest: `Documentation/architecture.md`, `chipsets.md`,
    `darwin26-boot.md`, `metal-glass.md`, `qemu.md`, `porting-checklist.md`,
    `images.md`.
- **HakiOS developer site**: <https://hakios-developers.com>
- Apple XNU source: <https://github.com/apple-oss-distributions/xnu>

## Boot chain and UEFI

- **Mu-Silicium** (UEFI for Snapdragon devices):
  <https://github.com/Project-Silicium/Mu-Silicium>
- **OpenCorePkg** (OpenCore/OpenDuet): <https://github.com/acidanthera/OpenCorePkg>
- Android boot image / dynamic partitions overview:
  <https://source.android.com/docs/core/architecture/partitions>

## Graphics

- Mesa (freedreno / ir3): <https://gitlab.freedesktop.org/mesa/mesa>
- Mesa documentation: <https://docs.mesa3d.org/>
- Apple AIR / Metal background (HakiOS `metal-glass.md` has the project-specific notes)

## Device tree and tools

- `dtc` (device tree compiler):
  <https://git.kernel.org/pub/scm/utils/dtc/dtc.git>
- Android `adb` and `fastboot` (platform-tools):
  <https://developer.android.com/tools/releases/platform-tools>

## Quest 3 and Horizon OS

- Meta Horizon developer documentation: <https://developers.meta.com/horizon/>
- Meta Quest developer mode / ADB setup: see the "Device Setup" section of the
  Horizon developer docs.

## Apple images

- IPSW index: <https://ipsw.me>
- Apple open-source releases: <https://opensource.apple.com/>

> Apple IPSW files are not stored in this repository. Download and extract them
> locally on your own machine.
