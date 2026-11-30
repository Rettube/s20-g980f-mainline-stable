#!/bin/bash
# Flash mainline boot image to Samsung device via Heimdall.
# Adapted from z3s-mainline-linux deploy pattern.
#
# WARNING: Only flash boot, dtbo, lk3rd, userdata. Never S-Boot, PIT, modem, efs.
#
# Usage: ./tools/flash-z3s-style.sh <boot.img> [dtbo.img]

set -euo pipefail

if [ "$#" -lt 1 ]; then
    echo "Usage: $0 <boot.img> [dtbo.img]"
    exit 1
fi

BOOT_IMG="$1"
DTBO_IMG="${2:-}"

echo "==> Flashing boot image: $BOOT_IMG"
heimdall flash --BOOT "$BOOT_IMG" --no-reboot

if [ -n "$DTBO_IMG" ] && [ -f "$DTBO_IMG" ]; then
    echo "==> Flashing dtbo: $DTBO_IMG"
    heimdall flash --DTBO "$DTBO_IMG" --no-reboot
fi

echo "==> Done. Reboot to Download mode (VolDown + VolUp + USB) or power on."
