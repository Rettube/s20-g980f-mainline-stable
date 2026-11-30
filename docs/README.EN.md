# Nura + mainline Linux for Samsung Galaxy S20 4G (SM-G980F, x1slte)

Directory containing the mainline Linux and Nura port files for Samsung Galaxy S20 4G (SM-G980F, codename x1slte, Exynos 990 / exynos9830).

Status: early bring-up. Only boot DT so far.

## Related Exynos 990 Ports

| Device | Codename | mainline Status | Source |
|--------|----------|-----------------|--------|
| Galaxy S20 4G | x1slte | DT only (simplefb, RAM, keys) | upstream Linux ≥ 6.14 |
| Galaxy S20 5G | x1s | DT only | upstream Linux ≥ 6.14 |
| Galaxy S20 FE | r8s | works: DRM/KMS display, GPU Panfrost, Wi-Fi QCA6390, touch, cpufreq | bshbsh404/galaxy-s20fe-mainline-linux |
| Galaxy S20 Ultra | z3s | works: UFS root, GPU Panfrost, Wi-Fi BCM4375, sound in progress | Bentlybro/z3s-mainline-linux |

These ports provide ready bootchain: S-Boot → S-LK → lk3rd/uniLoader → mainline Linux.

## Links

- upstream DTS: `arch/arm64/boot/dts/exynos/exynos990-x1slte.dts` (Linux ≥ 6.14)
- lk3rd: github.com/exynos990-mainline/lk3rd
- uniLoader: github.com/ivoszbg/uniLoader
- z3s reference: github.com/Bentlybro/z3s-mainline-linux
- r8s reference: github.com/bshbsh404/galaxy-s20fe-mainline-linux
- exynos-linux (pmOS Duranium template): github.com/exynos-linux/device-template

## License

Port code is GPL-2.0 (as Linux kernel). Derivatives of Samsung DTB/firmwares are under their licenses, not distributed here.