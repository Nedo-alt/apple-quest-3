# Contributing

Thanks for helping. This project is early; evidence is more valuable than code
right now.

## Claim labels

Every result in docs, issues or PRs must be labelled by evidence level:

- **seen on hardware** — reproduced on a physical Quest 3 (say which firmware).
- **runs in QEMU** — verified only under emulation.
- **written only** — code or plan exists but has not run.

Do not promote a claim between levels without a log or command output.

## Ground rules

- Never commit Apple binaries, IPSWs, dyld caches, firmware blobs, or vendor
  files. Keep them out of git; describe how to obtain them locally instead.
- Hardware steps must be RAM-only until a recovery path is documented. Do not
  ask contributors to flash partitions in early phases.
- Redact serial numbers and device identifiers in logs before posting.
- One topic per PR. Include what you tested and what you did not.
- Project code and docs are MIT; patches to XNU are APSL 2.0. By contributing
  you agree to license your work under the same terms.

## Good first contributions

- Run `tools/collect-device-info.sh` on a Quest 3 and fill in
  `docs/QUEST3-HARDWARE.md`.
- Decompile the Quest 3 device tree and annotate display/PMIC/UFS/input nodes.
- Document the `fastboot getvar all` output and `fastboot boot` behavior.
- Reproduce the HakiOS QEMU baseline and report toolchain versions.
- Improve the boot-chain diagram in `docs/ARCHITECTURE.md`.
