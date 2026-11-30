# Porting Plan: mainline Linux + Nura on SM-G980F (x1slte)

## Stage 0 — Feasibility Check (Week 0)

1. Verify `Developer options → OEM unlocking` is available.
2. Write the build number; 5th-from-last digit = loader version (must be ≤ 9).
3. Make a full backup of user data (OEM unlock will wipe everything).
4. Install Heimdall (Linux) or Odin (Windows) on PC.
5. Install adb/fastboot, enable USB debugging.

---

## Stage 1 — Dumps and Hardware Map (Week 1)

1. Flash `boot`, `dtbo`, `vbmeta`, `super` partitions from device.
2. Decompile DTB/DTBO → `HARDWARE.EN.md` filled with display, touch, PMIC, pin addresses.
3. Run `tools/survey.sh`, collect clocks/regulators/i2c data.
4. Determine board revision and active dtbo overlay.

---

## Stage 2 — Kernel and Device Tree (Weeks 2-4)

1. Clone `exynos990-mainline/linux` (base, already contains x1slte DTS).
2. Apply `patches/` (UFS quirk, ACPM/S2MPS19, Panfrost G77, simpledrm, dwc3).
3. Update `dts/exynos990-x1slte.dts`: 8 GB RAM, USB, UFS, microSD, keys, display, touch.
4. Build kernel: `make ARCH=arm64 CROSS_COMPILE=aarch64-linux-gnu- defconfig` + fragment from `config/`.
5. Verify initramfs boots on device (via lk3rd/uniLoader).

---

## Stage 3 — Bootchain (Weeks 4-5)

1. Build lk3rd (exynos990-mainline/lk3rd) for x1slte.
2. Flash lk3rd to `boot` partition via Heimdall (Download mode).
3. Verify lk3rd fastboot interface.
4. Build uniLoader with kernel+DTB+initramfs.
5. Flash via `deploy-z3s-uniloader.sh` (adapt for x1slte).

---

## Stage 4 — Nura device-aport (Weeks 5-6)

1. `pmaports/device/testing/device-samsung-x1slte/` — already created (deviceinfo, APKBUILD).
2. `pmaports/device/testing/linux-postmarketos-exynos990/` — kernel aport (based on existing exynos9820, but with x1slte config).
3. Check `pmbootstrap deviceinfo_parse samsung-x1slte`.
4. Build `pmbootstrap install --sdcard=/dev/mmcblkX` or flash to internal memory.

---

## Stage 5 — First Boot and Debugging (Weeks 6-8)

1. USB console (ACM gadget) + network gadget (RNDIS) — recovery path.
2. simplefb → display works.
3. Touch via S2DOS05.
4. UFS as root (`/dev/sda32`).
5. Wi-Fi (brcmfmac + host_cap patch).

---

## Stage 6 — Refinement (Weeks 8+)

1. Full DRM/KMS display (exynos990-dpu, as on r8s).
2. 120 Hz only at FHD 1080×2400 (panel cannot do 120 Hz at WQHD).
3. Sound (ABOX Calliope DSP — complex, not solved even on z3s yet).
4. CPU DVFS, thermal regulation.
5. Modem, cameras, sensors — long-term.

---

## Risks

- Knox counter burns irreversibly.
- Incorrect bootloader flash = brick (requires Odin + stock firmware).
- No Samsung datasheets — much reverse engineering required.
- x1slte (8 GB RAM) ≠ x1s (12 GB RAM) — cannot blindly copy DTS from x1s.

---