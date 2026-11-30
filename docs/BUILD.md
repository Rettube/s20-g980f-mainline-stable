# Сборка ядра для x1slte

## Предварительные требования

- Linux-хост (x86_64 или arm64)
- Кросс-компилятор `aarch64-linux-gnu-gcc`
- `git`, `make`, `bc`, `bison`, `flex`, `openssl-dev`, `dtc`

## 1. Собрать ядро

```bash
cd s20-g980f-mainline-stable
chmod +x kernel/build.sh
./kernel/build.sh
```

Скрипт:
1. Клонирует стабильное ядро `v7.3.6` с `kernel.org` (можно задать `KERNEL_REF=...`)
2. Накладывает патчи из `kernel/patches/`, если они применяются чисто
3. Использует апстримный `exynos990-x1slte.dts` (резерв — `dts/exynos990-x1slte.dts`)
4. Применяет фрагмент конфига из `config/linux990-x1slte.config`
5. Собирает `Image` + `dtbs`; модули — с `MODULES=1`

## 2. Проверить DTB

```bash
dtc -I dtb -O dts -o x1slte.check.dts \
  kernel/linux990/arch/arm64/boot/dts/exynos/exynos990-x1slte.dtb
grep -E "model|compatible" x1slte.check.dts | head
```
