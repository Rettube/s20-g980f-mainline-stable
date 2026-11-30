#!/bin/bash
# Pack a boot image for lk3rd / uniLoader bootchain.
# Usage: ./tools/build-image.sh <kernel-image> <dtb> <initramfs> <output.img>
#
# Produces standard AOSP mkbootimg v2 container that lk3rd understands.
# Requires: mkbootimg (from android-tools or kdrag0n's fork)

set -euo pipefail

if [ "$#" -lt 4 ]; then
    echo "Usage: $0 <kernel-image> <dtb> <initramfs> <output.img>"
    exit 1
fi

KERNEL="$1"
DTB="$2"
INITRAMFS="${3:-}"
OUTPUT="$4"

mkbootimg \
    --kernel "$KERNEL" \
    --dtb "$DTB" \
    ${INITRAMFS:+--ramdisk "$INITRAMFS"} \
    --header 2 \
    --output "$OUTPUT"

echo "==> Built $OUTPUT"
