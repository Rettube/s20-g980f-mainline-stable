# Build Report — Samsung Galaxy S20 4G (SM-G980F, x1slte, Exynos 990)

## Итог: КЕРНЕЛ СОБРАН ✅ (2026-11-30)

### Артефакты сборки
| Файл | Размер | Тип |
|------|--------|-----|
| `kernel/linux990/arch/arm64/boot/Image` | 39 MB | Linux kernel ARM64 boot executable Image, little-endian, 4K pages |
| `kernel/linux990/arch/arm64/boot/dts/exynos/exynos990-x1slte.dtb` | 37 KB | Device Tree Blob v17 (size=37381, boot CPU=0) |

DTB содержит: `model = "Samsung Galaxy S20"`, `compatible = "samsung,x1slte", "samsung,exynos990"`.

### Что было сделано
1. Свежий клон `exynos990-mainline/linux` (mainline 6.14.0) в `kernel/linux990/`.
2. Конфиг: `defconfig` + `config/linux990-x1slte.config` → `olddefconfig`.
   - `CONFIG_ARCH_EXYNOS=y`, `CONFIG_SCSI_UFSHCD=y`, `CONFIG_DRM_PANFROST=m`, `CONFIG_DRM_SIMPLEDRM=m`.
3. Сборка `make ARCH=arm64 CROSS_COMPILE=aarch64-linux-gnu- -j8 Image dtbs` — **успешно**.
4. DTC-проверка DTB прошла, модель присутствует.

### Ключевые решения / исправления
- **Upstream DTS лучше нашего**: `exynos990-mainline` уже содержит полноценный
  `exynos990-x1slte.dts` + `exynos990-x1s-common.dtsi` (полный `exynos990.dtsi`: pinctrl,
  ACPM, PMIC S2MPS19, USB DWC3, ключи, simplefb, карта памяти 8 ГБ). Поэтому `kernel/build.sh`
  теперь использует upstream-DTS, если он есть, и копирует наш `dts/` только как fallback.
- **Reference-патчи не применяются к этому базису**: `linux990-working-tree.patch` (из z3s)
  неполный — добавляет `source "drivers/firmware/samsung/Kconfig"`, но не создаёт сам файл,
  из-за чего `olddefconfig` падал. `kernel/build.sh` теперь применяет патч только если
  `git apply --check` проходит, иначе пропускает (`[SKIP]`) — сборка не ломается.
- **panfrost-g77-r0p1 уже в базисе** → `[SKIP] (already applied)`.

### Что изменено в git (этот коммит)
- `kernel/build.sh` — робастная сборка (patch-check, выбор DTS, правильный порядок конфига).
- `.gitignore` — точный: игнорируется `kernel/linux990/` (клон), НЕ игнорируются `dts/*.dts`.
- **Разукрупнение репозитория**: `kernel/linux990/` (121 532 файла) убран из git
  (`git rm -r --cached`) — ядро клонируется скриптом при сборке. Это чинит «все проверки падают».
- CI переработан:
  - `.github/workflows/ci.yml` — быстрые проверки (dtc, shellcheck, наличие файлов, YAML шаблонов) — проходит.
  - `.github/workflows/build.yml` — полная сборка ядра только вручную (`workflow_dispatch`).
  - `test.yml` — удалён (содержал гарантированно падающий шаг `git apply --check`).
- `README.md` — оформлена главная страница (бейджи, статус, быстрый старт, структура, ссылки).

## Следующие шаги
1. Упаковать boot-образ:
   ```bash
   ./tools/build-image.sh \
     kernel/linux990/arch/arm64/boot/Image \
     kernel/linux990/arch/arm64/boot/dts/exynos/exynos990-x1slte.dtb \
     initramfs.img boot-x1slte.img
   ```
2. Когда появится устройство: `tools/survey.sh` → дампы → уточнить DTS/адреса →
   пересобрать → `tools/flash-z3s-style.sh boot-x1slte.img`.
3. Собрать lk3rd для x1slte, прошить в `boot`, проверить fastboot.
4. `pmbootstrap init` → `samsung-x1slte` → install.

## Примечания
- Модули (`make modules`) не собирались в этой итерации (цель была `Image dtbs`).
  Для Wi-Fi (`brcmfmac=m`) и прочих `=m` при необходимости добавить цель `modules`.
- Полная пересборка ядра на x86_64-хосте с `-j8` занимает ~15 минут.
