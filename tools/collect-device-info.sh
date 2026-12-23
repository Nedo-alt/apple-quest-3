#!/usr/bin/env bash
# Apple Quest 3 - Phase 0 read-only evidence collector.
#
# Collects device properties, kernel arguments, block map and device tree from
# a Quest 3 connected over adb. Nothing is written to the headset.
#
# Usage:
#   tools/collect-device-info.sh             # adb device must be connected
#   tools/collect-device-info.sh --fastboot  # run while device is in bootloader
#
# Output goes to device-dump/quest3-<timestamp>/ (gitignored).
# Review the files for serial numbers before sharing them publicly.

set -u

OUT="device-dump/quest3-$(date +%Y%m%d-%H%M%S)"
FASTBOOT=0
if [ "${1:-}" = "--fastboot" ]; then
    FASTBOOT=1
fi

if [ "$FASTBOOT" -eq 0 ]; then
    if ! command -v adb >/dev/null 2>&1; then
        echo "error: adb not found in PATH (install Android platform-tools)" >&2
        exit 1
    fi
    if ! adb get-state >/dev/null 2>&1; then
        echo "error: no adb device." >&2
        echo "Connect the Quest 3 by USB, enable Developer Mode, and accept the" >&2
        echo "USB debugging prompt in the headset." >&2
        exit 1
    fi
fi

mkdir -p "$OUT"
echo "Collecting into $OUT"

if [ "$FASTBOOT" -eq 0 ]; then
    capture_text() {
        name="$1"
        cmd="$2"
        adb shell "$cmd" 2>/dev/null | tr -d '\r' > "$OUT/$name.txt"
        if [ -s "$OUT/$name.txt" ]; then
            printf '  ok      %s\n' "$name"
        else
            printf '  empty   %s (skipped)\n' "$name"
            rm -f "$OUT/$name.txt"
        fi
    }

    capture_text getprop 'getprop'
    capture_text proc-cmdline 'cat /proc/cmdline'
    capture_text proc-bootconfig 'cat /proc/bootconfig'
    capture_text proc-cpuinfo 'cat /proc/cpuinfo'
    capture_text uname 'uname -a'
    capture_text proc-partitions 'cat /proc/partitions'
    capture_text block-by-name 'ls -l /dev/block/by-name'
    capture_text block-by-path 'ls -l /dev/block/by-path'
    capture_text drm 'ls -l /sys/class/drm'
    capture_text dmesg 'dmesg'

    # Binary device tree: use exec-out so it is not newline-translated.
    adb exec-out cat /sys/firmware/fdt > "$OUT/fdt.dtb" 2>/dev/null
    if [ -s "$OUT/fdt.dtb" ]; then
        echo "  ok      fdt.dtb"
    else
        echo "  empty   fdt.dtb (may need root or an unlocked build)"
        rm -f "$OUT/fdt.dtb"
    fi
else
    if ! command -v fastboot >/dev/null 2>&1; then
        echo "error: fastboot not found in PATH (install Android platform-tools)" >&2
        exit 1
    fi
    echo "  fastboot getvar all"
    fastboot getvar all > "$OUT/fastboot-getvar.txt" 2>&1 || true
    echo "  fastboot devices"
    fastboot devices > "$OUT/fastboot-devices.txt" 2>&1 || true
fi

count=$(find "$OUT" -type f | wc -l | tr -d ' ')
echo
echo "Wrote $count file(s) to $OUT"
echo "Check the dumps for serial numbers (getprop, fastboot-getvar) before sharing."
