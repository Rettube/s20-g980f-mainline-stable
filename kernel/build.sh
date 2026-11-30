#!/bin/bash
# Build mainline Linux for Samsung Galaxy S20 4G (x1slte, Exynos 990)
# Robust build: clean base + our DTS + our config fragment. Patches applied
# only if they cleanly apply (reference patches can be incomplete/mismatched).
#
# Requires: git, make, bc, bison, flex, libssl-dev, dtc, aarch64-linux-gnu-gcc

set -euo pipefail

# Kernel base. Defaults to current stable mainline (v7.3.6), which already
# carries complete Exynos 990 / x1slte DTS. Override with KERNEL_REPO/KERNEL_REF.
KERNEL_REPO="${KERNEL_REPO:-https://git.kernel.org/pub/scm/linux/kernel/git/stable/linux.git}"
KERNEL_REF="${KERNEL_REF:-v7.3.6}"
PORT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
# Absolute path: kernel tree lives under kernel/linux990 regardless of CWD.
KERNEL_DIR="$PORT_DIR/kernel/linux990"
CROSS_COMPILE="${CROSS_COMPILE:-aarch64-linux-gnu-}"
JOBS="${JOBS:-$(nproc)}"
ARCH="arm64"
DTS_DIR="arch/arm64/boot/dts/exynos"

echo "==> [1/6] Preparing kernel base..."
# Kernel source is included in the repository (based on stable v7.3.6 lineage).
# If you need to rebuild from pure upstream, run:
#   rm -rf kernel/linux990 && git clone --depth=1 --branch v7.3.6 \
#     https://git.kernel.org/pub/scm/linux/kernel/git/stable/linux.git kernel/linux990
# Then re-run this script.
if [ ! -f "$KERNEL_DIR/Makefile" ]; then
    rm -rf "$KERNEL_DIR"
    git clone --depth=1 --branch "$KERNEL_REF" "$KERNEL_REPO" "$KERNEL_DIR"
else
    echo "    $KERNEL_DIR already present — using existing kernel tree."
fi

cd "$KERNEL_DIR"

echo "==> [2/6] Applying port patches (only those that apply cleanly)..."
PATCH_DIR="$PORT_DIR/kernel/patches"
if [ -d "$PATCH_DIR" ]; then
    for patch in "$PATCH_DIR"/*.patch; do
        [ -f "$patch" ] || continue
        name="$(basename "$patch")"
        # git apply --check tells us if it applies cleanly. Reference patches
        # copied from other devices are often incomplete against this base.
        if git apply --check "$patch" 2>/dev/null; then
            git apply "$patch"
            echo "    [OK]   $name"
        elif git apply --reverse --check "$patch" 2>/dev/null; then
            echo "    [SKIP] $name (already applied in base)"
        else
            echo "    [SKIP] $name (does not apply cleanly to this base)"
        fi
    done
fi

echo "==> [3/6] Device tree selection..."
mkdir -p "$DTS_DIR"
if [ -f "$DTS_DIR/exynos990-x1slte.dts" ]; then
    echo "    Using upstream x1slte DTS (exynos990.dtsi + x1s-common.dtsi)."
    echo "    Upstream DTS: $(wc -c < "$DTS_DIR/exynos990-x1slte.dts") bytes"
else
    echo "    Upstream DTS missing; installing port DTS from dts/."
    cp "$PORT_DIR/dts/exynos990-x1slte.dts" "$DTS_DIR/exynos990-x1slte.dts"
    if ! file "$DTS_DIR/exynos990-x1slte.dts" | grep -qi "device tree\|ASCII"; then
        echo "    ERROR: copied DTS is not valid text. Aborting."
        file "$DTS_DIR/exynos990-x1slte.dts"
        exit 1
    fi
    echo "    Port DTS installed: $(wc -c < "$DTS_DIR/exynos990-x1slte.dts") bytes"
fi

echo "==> [4/6] Configuring kernel (defconfig + fragment)..."
make ARCH=$ARCH CROSS_COMPILE="$CROSS_COMPILE" defconfig >/dev/null
cat "$PORT_DIR/config/linux990-x1slte.config" >> .config
make ARCH=$ARCH CROSS_COMPILE="$CROSS_COMPILE" olddefconfig

echo "==> [5/6] Building Image + dtbs (-j$JOBS)..."
make ARCH=$ARCH CROSS_COMPILE="$CROSS_COMPILE" \
     KBUILD_BUILD_VERSION="1-Nura" \
     Image dtbs -j"$JOBS"

# Modules are optional: some external/downstream modules can fail to build on
# a cross host. Set MODULES=1 to build them too.
if [ "${MODULES:-0}" = "1" ]; then
    echo "==> [5b/6] Building modules (-j$JOBS)..."
    make ARCH=$ARCH CROSS_COMPILE="$CROSS_COMPILE" \
         KBUILD_BUILD_VERSION="1-Nura" \
         modules -j"$JOBS"
fi

echo "==> [6/6] Build complete."
echo "    Image:    arch/arm64/boot/Image"
echo "    Image.gz: arch/arm64/boot/Image.gz"
echo "    DTB:      arch/arm64/boot/dts/exynos/exynos990-x1slte.dtb"
ls -l arch/arm64/boot/Image arch/arm64/boot/dts/exynos/exynos990-x1slte.dtb 2>/dev/null || true
