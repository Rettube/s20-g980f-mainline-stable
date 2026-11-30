# Сборка ядра для x1slte

## Предварительные требования

- Linux-хост (x86_64 или arm64)
- Кросс-компилятор `aarch64-linux-gnu-gcc`
- `git`, `make`, `bc`, `bison`, `flex`, `openssl-dev`, `dtc`

## 1. Собрать ядро

```bash
cd /home/germanio/s20-g980f-port
chmod +x kernel/build.sh
./kernel/build.sh
```

Скрипт:
1. Клонирует `exynos990-mainline/linux` (основа — mainline ≥ 6.14 с апстримным x1slte DTS)
2. Накладывает патчи из `kernel/patches/` (если есть)
3. Копирует `dts/exynos990-x1slte.dts`
4. Применяет фрагмент конфига из `config/linux990-x1slte.config`
5. Собирает `Image`, `dtbs`, `modules`

## 2. Проверить DTB

```bash
dtc -I dtb -O dts -o x1slte.check.dts \
  kernel/linux990/arch/arm64/boot/dts/exynos/exynos990-x1slte.dtb
grep -E "model|compatible" x1slte.check.dts | head
```

## 3. Упаковать boot-образ (для lk3rd)

```bash
chmod +x tools/build-image.sh
./tools/build-image.sh \
  kernel/linux990/arch/arm64/boot/Image.gz \
  kernel/linux990/arch/arm64/boot/dts/exynos/exynos990-x1slte.dtb \
  initramfs.img \
  boot-x1slte.img
```

## 4. Прошить (когда устройство будет)

```bash
chmod +x tools/flash-z3s-style.sh
./tools/flash-z3s-style.sh boot-x1slte.img
```

> ⚠️ Только разделы `boot`, `dtbo`, `lk3rd`, `userdata`. Никогда не трогайте S-Boot, PIT, modem, efs.

## CI

Сборка запускается автоматически при пуше через `.github/workflows/build.yml`.
