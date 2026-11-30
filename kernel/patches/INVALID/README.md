# Quarantined patches (do not apply)

These four patches are **not valid diffs** and were never applicable to any
mainline tree:

| Patch | Problem |
|-------|---------|
| `backlight-simplefb-x1slte.patch` | Target path `drivers/gpu/drm/simple/simple-framebuffer.c` does not exist; invents `struct backlight_platform_data`. |
| `clock-exynos990-x1slte.patch` | Target path `drivers/clk/exynos/exynos990-clock.c` is wrong (real: `drivers/clk/samsung/clk-exynos990.c`); invents `CLK_X1SLTE_*` IDs. |
| `ufs-quirk-x1slte.patch` | Target path `drivers/scsi/ufs/ufshcd-plat.c` is wrong (real: `drivers/ufs/host/ufs-exynos.c`); invents `struct ufhcd_platform_data`. |
| `dts-x1slte-extensions.patch` | Target path `dts/exynos990-x1slte.dts` is wrong; content duplicates the upstream memory node. |

All four use placeholder index hashes (`a1b5c6d3e8f2`, `f6e5b9a7c2d4`) and
speculative code comments ("estimated from z3s devlog").

Real work will be rebased from the actual reference tree
(`exynos990-mainline/linux`) into `linux990-working-tree.patch` and, if still
needed, a rebased G77 patch.
