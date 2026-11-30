# Flashing Instructions for Samsung Galaxy S20 4G (SM-G980F, x1slte)

## ⚠️ Warning

- **Only `boot`, `dtbo`, `lk3rd`, `userdata` partitions and microSD** should be flashed during this process.
- **Never touch S-Boot, PIT, modem, efs** — incorrect flashing will guaranteed "brick" the device (requires full Odin restore).
- The Knox counter burns irreversibly when unlocking the bootloader or flashing non-stock loaders.

---

## Device Modes

### Download mode (Heimdall/Odin)
- Power off the phone
- Hold: **Volume Down + Volume Up**
- Connect USB cable
- Blue screen indicates Download mode

### Recovery mode
- Power off the phone
- Hold: **Volume Up + Power**

---

## PC Tools

- **Heimdall**: `sudo apt install heimdall-flash` (Linux) or Odin (Windows)
- **adb/fastboot**: `sudo apt install android-tools-adb android-tools-fastboot`

---

## 1. Install lk3rd (first time)

lk3rd is a shim bootloader that provides fastboot and allows loading mainline Linux.

```bash
# Clone lk3rd from exynos990-mainline
git clone https://github.com/exynos990-mainline/lk3rd.git
cd lk3rd

# Build lk3rd for x1slte
make x1slte_defconfig
make -j6

# Flash lk3rd to boot partition via Heimdall
heimdall flash --BOOT lk3rd-x1slte.img --no-reboot
```

After flashing, the phone should enter the lk3rd fastboot interface when holding **Volume Down** during boot.

---

## 2. Flash Kernel + initramfs

### Option A: fastboot boot (if lk3rd supports it)
```bash
fastboot boot boot-lk3rd.img
```

### Option B: flash permanently via Heimdall
```bash
heimdall flash --BOOT boot-lk3rd.img --no-reboot
```

---

## 3. Recovery if Failed

### Restore stock boot image
```bash
# Flash stock boot image (previously dumped)
heimdall flash --BOOT stock-boot.img
```

### If lk3rd is broken
- Re-flash lk3rd as shown above
- Or restore stock via Odin (full firmware package from Samsung/SamMobile)

---

## 4. Nura rootfs

```bash
pmbootstrap init    # select device samsung-x1slte
pmbootstrap install --sdcard=/dev/mmcblkX   # or flash to internal memory
pmbootstrap flasher flash_kernel
pmbootstrap flasher flash_rootfs
```

For x1slte with internal UFS (`/dev/sda32`) — see Stage 4 in `docs/PLAN.EN.md`.