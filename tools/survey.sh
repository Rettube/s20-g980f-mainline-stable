#!/bin/bash
# survey.sh - Run this ON THE DEVICE (via adb shell, root required).
# Collects hardware ground-truth for the x1slte port: partitions, DTB, clocks,
# pins, regulators, panel, touch, PMIC, RAM map.
# Output goes to ./survey-$(date +%Y%m%d-%H%M%S)/ on the phone's internal storage.

set -euo pipefail

OUTDIR="/sdcard/s20-survey-$(date +%Y%m%d-%H%M%S)"
mkdir -p "$OUTDIR"

echo "[survey] Output: $OUTDIR"

# 1. Partition table
echo "[1/12] Partitions..."
cat /proc/partitions > "$OUTDIR/partitions.txt" 2>/dev/null || true
ls -la /dev/block/by-name/ > "$OUTDIR/by-name.txt" 2>/dev/null || true

# 2. Boot image + dtbo dump (if by-name exists)
for p in boot dtbo vbmeta; do
    if [ -b "/dev/block/by-name/$p" ]; then
        dd if="/dev/block/by-name/$p" of="$OUTDIR/$p.img" bs=4096 2>/dev/null && \
            echo "  dumped $p"
    fi
done

# 3. RAM map
cat /proc/iomem > "$OUTDIR/iomem.txt" 2>/dev/null || true
cat /proc/meminfo > "$OUTDIR/meminfo.txt" 2>/dev/null || true

# 4. Device tree (if /sys/firmware/fdt exists)
if [ -d /sys/firmware/fdt ]; then
    cp -r /sys/firmware/fdt "$OUTDIR/fdt" 2>/dev/null || true
fi

# 5. CPU info
cat /proc/cpuinfo > "$OUTDIR/cpuinfo.txt" 2>/dev/null || true

# 6. Clock tree (debugfs)
if [ -d /sys/kernel/debug/clk ]; then
    find /sys/kernel/debug/clk -type f -exec sh -c 'echo "=== $1 ==="; cat "$1"' _ {} \; > "$OUTDIR/clk.txt" 2>/dev/null || true
fi

# 7. Regulators
if [ -d /sys/class/regulator ]; then
    for r in /sys/class/regulator/*; do
        echo "=== $(basename $r) ===" >> "$OUTDIR/regulators.txt"
        cat "$r/name" >> "$OUTDIR/regulators.txt" 2>/dev/null || true
        cat "$r/microvolts" >> "$OUTDIR/regulators.txt" 2>/dev/null || true
        cat "$r/state" >> "$OUTDIR/regulators.txt" 2>/dev/null || true
    done
fi

# 8. I2C devices
if [ -d /sys/bus/i2c/devices ]; then
    ls /sys/bus/i2c/devices/ > "$OUTDIR/i2c-devices.txt" 2>/dev/null || true
fi

# 9. Panel / graphics info
cat /proc/fb > "$OUTDIR/fb.txt" 2>/dev/null || true
ls /sys/class/graphics/ > "$OUTDIR/graphics.txt" 2>/dev/null || true

# 10. USB / PCIe
lsusb > "$OUTDIR/lsusb.txt" 2>/dev/null || true
lspci > "$OUTDIR/lspci.txt" 2>/dev/null || true

# 11. Build properties
getprop > "$OUTDIR/build.prop.txt" 2>/dev/null || true

# 12. Loaded modules
lsmod > "$OUTDIR/lsmod.txt" 2>/dev/null || true

echo "[survey] Done. Files:"
ls -la "$OUTDIR"

# Copy to host if adb is available from outside
if command -v adb >/dev/null 2>&1; then
    echo "[survey] You can pull with: adb pull $OUTDIR"
fi
