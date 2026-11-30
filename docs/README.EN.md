# Nura + mainline Linux for Samsung Galaxy S20 4G (SM-G980F, x1slte)

[![CI](https://github.com/Rettube/s20-g980f-mainline-stable/actions/workflows/ci.yml/badge.svg)](https://github.com/Rettube/s20-g980f-mainline-stable/actions/workflows/ci.yml)
[![License: GPL-2.0](https://img.shields.io/badge/License-GPL--2.0-blue.svg)](LICENSE)
[![SoC: Exynos 990](https://img.shields.io/badge/SoC-Exynos%20990-green.svg)](https://en.wikipedia.org/wiki/Exynos_990)
[![Kernel: stable 7.3.6](https://img.shields.io/badge/Kernel-stable%207.3.6-orange.svg)](https://git.kernel.org/pub/scm/linux/kernel/git/stable/linux.git)

Port of mainline Linux and Nura (a postmarketOS-like distribution) to the
**Samsung Galaxy S20 4G (SM-G980F, codename `x1slte`, Exynos 990 / exynos9830)**.

> 🇷🇺 Русская версия: [README.md](README.md)
>
> This is the **stable-branch** repository (Linux **v7.3.6** from `kernel.org`).
> The first port variant based on the `exynos990-mainline/linux` fork (6.14-rc2)
> is kept separately: [s20-g980f-linuxbuild](https://github.com/Rettube/s20-g980f-linuxbuild).

---

## Status

| Stage | State |
|-------|-------|
| Device Tree (8 GB RAM, simplefb, keys, SoC) | ✅ upstream, compiles |
| Kernel `Image` (arm64, 4K pages) | 🟡 building from stable v7.3.6 |
| Boot image (mkbootimg v2 for lk3rd) | ✅ packs successfully |
| Boot chain (S-Boot → S-LK → lk3rd) | 🟡 prepared, waiting for device |
| Display / touch / UFS / Wi-Fi | ⏳ after hardware dumps |

**Key change vs. the first branch:** stable v7.3.6 already ships the full
`exynos990.dtsi`, `exynos990-x1s-common.dtsi` and `exynos990-x1slte.dts`
(8 GB memory map), so the kernel builds from clean upstream without a vendor fork.

---

## Quick start (kernel build)

```bash
# 1. Dependencies (Debian/Ubuntu)
sudo apt-get install -y gcc-aarch64-linux-gnu make bc bison flex \
    libssl-dev device-tree-compiler git

# 2. Build (clones stable v7.3.6, applies config, builds Image + DTB)
git clone https://github.com/Rettube/s20-g980f-mainline-stable.git
cd s20-g980f-mainline-stable
./kernel/build.sh

# 3. Result
ls -lh kernel/linux990/arch/arm64/boot/Image
ls -lh kernel/linux990/arch/arm64/boot/dts/exynos/exynos990-x1slte.dtb
```

Override the kernel base:

```bash
KERNEL_REF=v7.3.6 ./kernel/build.sh     # any stable branch/tag
MODULES=1 ./kernel/build.sh             # also build modules
```

Details: [docs/BUILD.EN.md](docs/BUILD.EN.md) · [docs/BUILD_RU.md](docs/BUILD_RU.md)

---

## Repository layout

```
.
├── config/linux990-x1slte.config   # Kernel config fragment (Exynos 990)
├── dts/exynos990-x1slte.dts         # Fallback device tree source (port)
├── kernel/
│   ├── build.sh                     # Build script (clones stable v7.3.6)
│   ├── patches/                     # Patches (UFS, ACPM, Panfrost G77, …)
│   └── linux990/                    # Kernel clone (NOT in git, built by script)
├── bootloader/
│   ├── README                       # Boot chain description
│   ├── exynos990-x1slte.diff        # u-boot reference diff
│   └── lk3rd/                       # lk3rd reference files
├── tools/
│   ├── build-image.sh               # Boot image packer (mkbootimg v2)
│   ├── flash-z3s-style.sh           # Heimdall flashing
│   └── survey.sh                    # Hardware dump (adb root)
├── pmaports/device/testing/         # Nura/pmOS packages (device + kernel)
├── docs/                            # Documentation (RU + EN)
└── .github/                         # CI, issue templates, templates
```

---

## Related Exynos 990 ports

| Device | Codename | mainline status | Source |
|--------|----------|-----------------|--------|
| Galaxy S20 4G | **x1slte** | this repository | — |
| Galaxy S20 5G | x1s | DT upstream | Linux ≥ 6.14 |
| Galaxy S20 FE | r8s | DRM/KMS display, Panfrost, Wi-Fi QCA6390, touch, cpufreq | [bshbsh404/galaxy-s20fe-mainline-linux](https://github.com/bshbsh404/galaxy-s20fe-mainline-linux) |
| Galaxy S20 Ultra | z3s | UFS root, Panfrost, Wi-Fi BCM4375, sound in progress | [Bentlybro/z3s-mainline-linux](https://github.com/Bentlybro/z3s-mainline-linux) |

Shared chain: **S-Boot → S-LK → lk3rd/uniLoader → mainline Linux**.
Stock S-LK cannot boot mainline directly — a shim (lk3rd or uniLoader) is required.

---

## Links

- stable kernel: [`linux-7.3.6`](https://git.kernel.org/pub/scm/linux/kernel/git/stable/linux.git/tag/?h=v7.3.6)
- upstream DTS: [`arch/arm64/boot/dts/exynos/exynos990-x1slte.dts`](https://git.kernel.org/pub/scm/linux/kernel/git/stable/linux.git/tree/arch/arm64/boot/dts/exynos/exynos990-x1slte.dts?h=v7.3.6) (Linux ≥ 6.14)
- First port branch (6.14-rc2): [s20-g980f-linuxbuild](https://github.com/Rettube/s20-g980f-linuxbuild)
- Bootloader: [exynos990-mainline/lk3rd](https://github.com/exynos990-mainline/lk3rd)
- uniLoader: [ivoszbg/uniLoader](https://github.com/ivoszbg/uniLoader)
- z3s reference: [Bentlybro/z3s-mainline-linux](https://github.com/Bentlybro/z3s-mainline-linux)
- r8s reference: [bshbsh404/galaxy-s20fe-mainline-linux](https://github.com/bshbsh404/galaxy-s20fe-mainline-linux)

---

## How to help

- **Have a device?** Run [`tools/survey.sh`](tools/survey.sh) via `adb root` and submit the output with the **Hardware Dump** issue template.
- **Code?** See [CONTRIBUTING.md](.github/CONTRIBUTING.md).
- **Bug/idea?** Open an issue — templates are ready.

---

## License

Port code is **GPL-2.0** (same as the Linux kernel). Derivatives of Samsung
DTB/firmware remain under their own licenses and are not distributed here.
See [LICENSE](LICENSE).
