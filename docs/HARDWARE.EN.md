# Hardware Specification Samsung Galaxy S20 4G (SM-G980F, x1slte)

This file is filled as dumps are taken from the device. Sources:
- stock DTB/DTBO from `dtbo` partition (decompile via `dtc -I dtb -O dts`)
- Samsung vendor kernel 4.19.87 (opensource.samsung.com)
- `tools/survey.sh` (run on device via adb)

## Hardware Composition (from open sources, requires verification)

| Component | Expected | Status | Source |
|-----------|----------|--------|--------|
| SoC | Exynos 990 (exynos9830) | ✅ known | LineageOS wiki |
| RAM | 8 GB | ✅ known | phonemore.com |
| Storage | UFS 3.0, 128 GB | ✅ known | upstream DTS x1slte |
| Display | Dynamic AMOLED 1440×3200, 120 Hz (FHD only) | ⚠️ panel unknown | phonemore.com |
| Panel | s6e3hab "hubble3" (like z3s?) | ⚠️ | z3s devlog |
| Touch | Y79A / s6sy761 via S2DOS05 | ⚠️ | z3s devlog |
| PMIC | S2MPS19 + S2MPS22 | ⚠️ | z3s devlog |
| Charger | MAX77705 | ⚠️ | z3s devlog |
| Wi-Fi | BCM4375 (PCIe) | ⚠️ | z3s devlog (S20 Ultra) |
| Bluetooth | BCM4375 (UART1) | ⚠️ | z3s devlog |
| Modem | Samsung Shannon | ❌ not studied | |
| Cameras | 12 MP + 64 MP + 12 MP | ❌ not mainline supported | |

---

## Required Dumps

1. `adb shell su -c "dd if=/dev/block/by-name/boot of=/sdcard/boot.img"`
2. `adb shell su -c "dd if=/dev/block/by-name/dtbo of=/sdcard/dtbo.img"`
3. `adb shell su -c "dd if=/dev/block/by-name/vbmeta of=/sdcard/vbmeta.img"`
4. `adb pull /sdcard/boot.img ./` and etc.
5. `dtc -I dtb -O dts -o boot.dts boot.img` (or extract DTB from bootloader)
6. Run `tools/survey.sh` on the device

---

## Board Revision

S-LK verifies `androidboot.revision` against entries in DTBO. To find your revision:
- `getprop ro.hardware` or `getprop androidboot.revision`
- On z3s, revision was 23 (0x17), active dtbo_idx = 8