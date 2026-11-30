# Contributing to s20-g980f-linuxbuild

Thank you for wanting to contribute to the Samsung Galaxy S20 4G (SM-G980F, x1slte) mainline Linux port!

## How You Can Help

Currently, this is a preparatory repository waiting for device availability. Here's how you can help:

### 1. If You Have the Device

The most valuable contribution right now is obtaining hardware ground-truth:

```bash
# Run the survey script via adb root
./tools/survey.sh

# This will dump:
# - Panel/framebuffer addresses
# - Touchscreen IRQ and coefficients
# - PMIC register values
# - USB DWC3 configuration
# - Memory map details
# - Partition information
```

Once you have the output:
1. Revise `dts/exynos990-x1slte.dts` under new addresses
2. Run `./kernel/build.sh` to compile the kernel
3. Run `./tools/build-image.sh` to pack the boot image
4. Run `./tools/flash-z3s-style.sh` to flash via Heimdall
5. Submit a hardware dump issue (see `.github/ISSUE_TEMPLATE/hardware_dump.yml`)

### 2. If You Want to Contribute Code

- Fix/test reference patches in `kernel/patches/`
- Improve `tools/build-image.sh` or `tools/flash-z3s-style.sh`
- Add support for additional peripherals (Wi-Fi, cellular, etc.)
- Improve documentation in `docs/`
- Help with pmOS/Nura package maintenance

### 3. If You Want to Report Issues

Use the issue templates in `.github/ISSUE_TEMPLATE/`:
- `bug_report.yml` - for bugs and problems
- `feature_request.yml` - for new features
- `hardware_dump.yml` - for device hardware information

## Development Workflow

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/foo`)
3. Commit your changes
4. Push to your fork (`git push origin feature/foo`)
5. Open a Pull Request

## Goals

- Mainline Linux 6.12+ support for Exynos 990
- Working bootchain: S-Boot → S-LK → lk3rd/uniLoader → mainline Linux
- Complete mainline driver support (display, touch, UFS, Wi-Fi, cellular)
- postmarketOS/Nura installability

## License

Port code is GPL-2.0 (as kernel Linux). See LICENSE file for details.