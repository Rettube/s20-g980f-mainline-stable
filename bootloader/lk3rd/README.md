lk3rd - A (3rd stage?!) bootloader for Exynos 990 devices.

About this repository:
---------------------
This directory contains reference files from the lk3rd project
(exynos990-mainline/lk3rd) for the Samsung Galaxy S20 4G (SM-G980F, x1slte) mainline Linux port.

lk3rd is a testing bootloader for Exynos SoCs that based on Linaro's source
code for their Exynos 850 board, which contained code for Exynos 990 as well.

Bootchain for our port:
-----------------------
S-Boot -> S-LK -> lk3rd/uniLoader -> mainline Linux

lk3rd relocates itself, sets up Peripherals, DECON, USB and UFS, but doesn't use
the display, instead using the framebuffer. Fastboot text appears when launched,
ready to take commands from the user.

Key features that work:
- Booting
- Display (with DECON)
- UFS
- USB

Reference from the original lk3rd project:
- Based on Linaro's Exynos 850 board source with Exynos 990 code
- Boards supported include: x1s, z3s, r8s, c1s, and others
- UFS, USB, and display initialization works

Our port setup:
---------------
We use tools/build-image.sh (mkbootimg v2) to create boot images that lk3rd
understands. The flashing is done via Heimdall in Download mode.

See also:
- tools/build-image.sh - packs boot images for lk3rd
- tools/flash-z3s-style.sh - Heimdall flash script
- dts/exynos990-x1slte.dts - Device tree source
- config/linux990-x1slte.config - Kernel config fragment

License:
--------
See LICENSE file in this directory (MIT license, original lk3rd also uses MIT).

Original lk3rd repository: https://github.com/exynos990-mainline/lk3rd