# Build Instructions for mainline Linux + Nura on Samsung Galaxy S20 4G (SM-G980F, x1slte)

## ⚠️ Important Warning

- **Only boot, dtbo, lk3rd, userdata partitions and microSD** are flashed in this process.
- **Never touch S-Boot, PIT, modem, efs** — improper flashing will guaranteed "brick" the device (requires full Odin restore).
- The Knox counter burns irreversibly during bootloader unlock/flashing.
- x1slte has **8 GB RAM**, distinguish from x1s (12 GB) — do not blindly copy DTS from x1s.

---

## 1. Prerequisites (Host Machine)

### Operating System
- Linux x86_64 (Ubuntu/Debian recommended) or arm64
- Minimum version: 20.04 LTS

### Package Installation
```bash
sudo apt-get update
sudo apt-get install -y \
    gcc-aarch64-linux-gnu \
    make \
    bc \
    bison \
    flex \
    libssl-dev \
    device-tree-compiler \
    git \
    heimdall-flash \
    android-tools-adb \
    android-tools-fastboot
```

### Optional (for faster build)
- `qemu-user` — for emulation on host
- `ccache` — kernel build acceleration
- `lsb-release` — for Android version identification

---

## 2. Repository Cloning and Preparation

```bash
git clone https://github.com/Rettube/s20-g980f-mainline-stable.git
cd s20-g980f-mainline-stable
```

The repository contains:
- `kernel/linux990/` — clone of stable v7.3.6 kernel (created by the script, not tracked in git)
- `dts/exynos990-x1slte.dts` — Device Tree Source
- `config/linux990-x1slte.config` — kernel config fragment
- `kernel/patches/` — patch set (UFS quirk, ACPM/S2MPS19, Panfrost G77, simpledrm, dwc3)
- `bootloader/lk3rd/` — bootloader shim
- `tools/` — helper scripts
- `pmaports/` — postmarketOS/Nura packages
- `docs/` — documentation

---

## 3. Kernel Build

### 3.1 Configuration
```bash
chmod +x kernel/build.sh
./kernel/build.sh
```

What `kernel/build.sh` does:
1. Clones stable `v7.3.6` from `kernel.org` (override with `KERNEL_REF=...`)
2. Applies patches from `kernel/patches/` only if they pass `git apply --check`
3. Uses the upstream `exynos990-x1slte.dts` (complete in v7.3.6); `dts/` is a fallback
4. Applies config fragment from `config/linux990-x1slte.config`
5. Builds `Image` + `dtbs`; modules with `MODULES=1`

### 3.2 Manual Configuration (if needed)
```bash
cd kernel/linux990

# Apply default defconfig
make ARCH=arm64 CROSS_COMPILE=aarch64-linux-gnu- defconfig

# Apply fragment config
cp ../config/linux990-x1slte.config .config
make ARCH=arm64 CROSS_COMPILE=aarch64-linux-gnu- olddefconfig

# Optional: interactive menuconfig
make ARCH=arm64 CROSS_COMPILE=aarch64-linux-gnu- menuconfig
```

### 3.3 Compilation
```bash
# Build Image + dtbs (faster, without modules)
make ARCH=arm64 CROSS_COMPILE=aarch64-linux-gnu- -j$(nproc) Image dtbs

# Or via script (modules optional):
./kernel/build.sh            # Image + dtbs
MODULES=1 ./kernel/build.sh  # Image + dtbs + modules
```

### 3.4 DTB Verification
```bash
dtc -I dtb -O dts -o /tmp/x1slte.check.dts \
  kernel/linux990/arch/arm64/boot/dts/exynos/exynos990-x1slte.dtb
grep -q "Samsung Galaxy S20" /tmp/x1slte.check.dts && echo "DTB: OK" || echo "DTB: WARNING"
```

---

## 4. Boot Image Packing (for lk3rd)

```bash
chmod +x tools/build-image.sh

# Syntax: build-image.sh Image DTB initramfs output.img
./tools/build-image.sh \
  kernel/linux990/arch/arm64/boot/Image \
  kernel/linux990/arch/arm64/boot/dts/exynos/exynos990-x1slte.dtb \
  initramfs.img \
  boot-x1slte.img
```

**Result**: `boot-x1slte.img` — packed image for Heimdall flashing.

### `tools/build-image.sh` Content
- Uses `mkbootimg v2` to create the container
- Image contains: Kernel (Image) + DTB + ramdisk (initramfs)
- Format compatible with lk3rd/uniLoader

---

## 5. Flashing via Heimdall (when device is available)

### 5.1 Preparation for Flashing

#### Enabling Download Mode
1. Fully power off the phone
2. Hold buttons: **Volume Down + Volume Up**
3. Connect USB cable to PC
4. Phone should boot to Download mode (blue screen)

#### Verify Connection
```bash
heimdall print-pit
heimdall detect
# Expected: Device found in Download mode
```

### 5.2 Flashing the boot Image

```bash
chmod +x tools/flash-z3s-style.sh

# Flash only boot and dtbo partitions
./tools/flash-z3s-style.sh boot-x1slte.img
```

**`tools/flash-z3s-style.sh` does:**
- `heimdall flash --BOOT boot-x1slte.img --no-reboot`
- `heimdall flash --dtbo x1slte.dtb --no-reboot`
- (Can also flash lk3rd separately, see docs/FLASH.md)

### 5.3 Flashing lk3rd (first time or update)

```bash
# First, build lk3rd (see docs/FLASH.md)
git clone https://github.com/exynos990-mainline/lk3rd.git
cd lk3rd
make x1slte_defconfig
make -j6

# Flash lk3rd into boot partition
heimdall flash --BOOT lk3rd-x1slte.img --no-reboot
```

After flashing lk3rd, the phone should show a fastboot interface when holding **Volume Down** during boot.

### 5.4 Fastboot Boot (quick test)
```bash
# If lk3rd is already installed and working:
fastboot boot boot-x1slte.img

# Or via lk3rd interface:
fastboot boot <path to image>
```

---

## 6. Post-Flash Steps (bring-up)

After successful flashing and lk3rd boot:

### 6.1 USB Console and Network
```bash
# Connect RNDIS network
adb usb

# Or via lk3rd fastboot interface
fastboot usb
```

### 6.2 Basic Functionality Check
- **Display**: simplefb should work (check `dmesg`)
- **Touch**: via S2DOS05/PMIC registers (requires `survey.sh` dumps)
- **UFS**: root filesystem should mount
- **Wi-Fi**: brcmfmac (requires host_cap patch)

### 6.3 Full pmOS/Nura Install
```bash
pmbootstrap init    # select device samsung-x1slte
pmbootstrap install --sdcard=/dev/mmcblkX
# Or flash to internal UFS memory
pmbootstrap flasher flash_kernel
pmbootstrap flasher flash_rootfs
```

---

## 7. Troubleshooting

### 7.1 Phone won't boot
1. Flash stock `boot.img` via Heimdall:
   ```bash
   heimdall flash --BOOT stock-boot.img
   ```
2. If lk3rd is broken — re-flash lk3rd or restore stock via Odin (full Samsung firmware from Samsung/SamMobile).

### 7.2 Kernel panic on boot
- Verify DTB addresses match real hardware
- Ensure `initramfs` contains necessary drivers
- Check `dmesg` via USB console or lk3rd logs

### 7.3 Knox counter damaged
- This is irreversible. Samsung Pay, Secure Folder and other Knox features will stop working.
- Do not lie about Knox status during warranty service.

---

## 8. Where to Get Help

- **Documentation**: `docs/BUILD.md`, `docs/FLASH.md`, `docs/HARDWARE.md`, `docs/PLAN.md`
- **CI/build logs**: `.github/workflows/build.yml` runs on every push
- **Issue tracker**: `.github/ISSUE_TEMPLATE/hardware_dump.yml` — for submitting device dumps
- **Community**: mainline Linux Exynos port communities (IRC, Telegram, forums)

---

## 8. Pre-Build Checklist

- [ ] Linux host with `gcc-aarch64-linux-gnu`
- [ ] Bootloader unlocked (ODM unlock in Samsung dev menu)
- [ ] Full user data backup made
- [ ] Heimdall installed and recognized in Download mode
- [ ] Device firmware number checked (5th-from-last digit ≤ 9 for custom loaders)
- [ ] Repository `s20-g980f-linuxbuild` cloned
- [ ] `boot`, `dtbo`, `vbmeta` dumps from device (just in case)