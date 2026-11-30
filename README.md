# Nura + mainline Linux для Samsung Galaxy S20 4G (SM-G980F, x1slte)

[![CI](https://github.com/Rettube/s20-g980f-mainline-stable/actions/workflows/ci.yml/badge.svg)](https://github.com/Rettube/s20-g980f-mainline-stable/actions/workflows/ci.yml)
[![License: GPL-2.0](https://img.shields.io/badge/License-GPL--2.0-blue.svg)](LICENSE)
[![SoC: Exynos 990](https://img.shields.io/badge/SoC-Exynos%20990-green.svg)](https://en.wikipedia.org/wiki/Exynos_990)
[![Kernel: stable 7.3.6](https://img.shields.io/badge/Kernel-stable%207.3.6-orange.svg)](https://git.kernel.org/pub/scm/linux/kernel/git/stable/linux.git)

Порт mainline-ядра Linux и Nura (postmarketOS-подобный дистрибутив) на
**Samsung Galaxy S20 4G (SM-G980F, codename `x1slte`, Exynos 990 / exynos9830)**.

> 🇬🇧 English version: [README.EN.md](README.EN.md)
>
> Это репозиторий **стабильной ветки** (Linux **v7.3.6** из `kernel.org`).
> Первый вариант порта на базе форка `exynos990-mainline/linux` (6.14-rc2)
> сохранён отдельно: [s20-g980f-linuxbuild](https://github.com/Rettube/s20-g980f-linuxbuild).

---

## Статус

| Этап | Состояние |
|------|-----------|
| Device Tree (8 ГБ RAM, simplefb, keys, SoC) | ✅ в upstream, компилируется |
| Ядро `Image` (arm64, 4K pages) | 🟡 собирается из stable v7.3.6 |
| Boot-образ (mkbootimg v2 для lk3rd) | ✅ упаковывается |
| Загрузочная цепочка (S-Boot → S-LK → lk3rd) | 🟡 подготовлена, ждёт устройства |
| Дисплей / тач / UFS / Wi-Fi | ⏳ после получения дампов с устройства |

**Ключевое изменение относительно первой ветки:** stable v7.3.6 уже содержит
полный `exynos990.dtsi`, `exynos990-x1s-common.dtsi` и `exynos990-x1slte.dts`
(карта памяти 8 ГБ), поэтому ядро собирается из чистого upstream без
вендорного форка.

---

## Быстрый старт (сборка ядра)

```bash
# 1. Зависимости (Debian/Ubuntu)
sudo apt-get install -y gcc-aarch64-linux-gnu make bc bison flex \
    libssl-dev device-tree-compiler git

# 2. Сборка (клонирует stable v7.3.6, применяет конфиг, собирает Image + DTB)
git clone https://github.com/Rettube/s20-g980f-mainline-stable.git
cd s20-g980f-mainline-stable
./kernel/build.sh

# 3. Результат
ls -lh kernel/linux990/arch/arm64/boot/Image
ls -lh kernel/linux990/arch/arm64/boot/dts/exynos/exynos990-x1slte.dtb
```

Переопределить базу ядра:

```bash
KERNEL_REF=v7.3.6 ./kernel/build.sh     # любая stable-ветка/tag
MODULES=1 ./kernel/build.sh             # дополнительно собрать модули
```

Подробно: [docs/BUILD_RU.md](docs/BUILD_RU.md) · [docs/BUILD.EN.md](docs/BUILD.EN.md)

---

## Структура репозитория

```
.
├── config/linux990-x1slte.config   # Фрагмент конфига ядра (Exynos 990)
├── dts/exynos990-x1slte.dts         # Резервный Device Tree source (порт)
├── kernel/
│   ├── build.sh                     # Скрипт сборки (клонирует stable v7.3.6)
│   ├── patches/                     # Патчи (UFS, ACPM, Panfrost G77, …)
│   └── linux990/                    # Клон ядра (НЕ в git, собирается скриптом)
├── bootloader/
│   ├── README                       # Описание цепочки загрузки
│   ├── exynos990-x1slte.diff        # u-boot reference diff
│   └── lk3rd/                       # Справочные файлы lk3rd
├── tools/
│   ├── build-image.sh               # Упаковка boot.img (mkbootimg v2)
│   ├── flash-z3s-style.sh           # Прошивка через Heimdall
│   └── survey.sh                    # Дамп hardware с устройства (adb root)
├── pmaports/device/testing/         # Пакеты Nura/pmOS (device + kernel)
├── docs/                            # Документация (RU + EN)
└── .github/                         # CI, issue templates, шаблоны
```

---

## Смежные порты Exynos 990

| Устройство | Codename | Статус mainline | Источник |
|------------|----------|-----------------|----------|
| Galaxy S20 4G | **x1slte** | этот репозиторий | — |
| Galaxy S20 5G | x1s | DT в upstream | Linux ≥ 6.14 |
| Galaxy S20 FE | r8s | дисплей DRM/KMS, Panfrost, Wi-Fi QCA6390, тач, cpufreq | [bshbsh404/galaxy-s20fe-mainline-linux](https://github.com/bshbsh404/galaxy-s20fe-mainline-linux) |
| Galaxy S20 Ultra | z3s | UFS root, Panfrost, Wi-Fi BCM4375, звук в работе | [Bentlybro/z3s-mainline-linux](https://github.com/Bentlybro/z3s-mainline-linux) |

Общая цепочка: **S-Boot → S-LK → lk3rd/uniLoader → mainline Linux**.
Стоковый S-LK не грузит mainline напрямую — нужен шим (lk3rd или uniLoader).

---

## Ссылки

- stable-ядро: [`linux-7.3.6`](https://git.kernel.org/pub/scm/linux/kernel/git/stable/linux.git/tag/?h=v7.3.6)
- upstream DTS: [`arch/arm64/boot/dts/exynos/exynos990-x1slte.dts`](https://git.kernel.org/pub/scm/linux/kernel/git/stable/linux.git/tree/arch/arm64/boot/dts/exynos/exynos990-x1slte.dts?h=v7.3.6) (Linux ≥ 6.14)
- Первая ветка порта (6.14-rc2): [s20-g980f-linuxbuild](https://github.com/Rettube/s20-g980f-linuxbuild)
- Загрузчик: [exynos990-mainline/lk3rd](https://github.com/exynos990-mainline/lk3rd)
- uniLoader: [ivoszbg/uniLoader](https://github.com/ivoszbg/uniLoader)
- z3s референс: [Bentlybro/z3s-mainline-linux](https://github.com/Bentlybro/z3s-mainline-linux)
- r8s референс: [bshbsh404/galaxy-s20fe-mainline-linux](https://github.com/bshbsh404/galaxy-s20fe-mainline-linux)

---

## Как помочь

- **Есть устройство?** Запустите [`tools/survey.sh`](tools/survey.sh) через `adb root` и пришлите вывод через issue-шаблон **Hardware Dump**.
- **Код?** См. [CONTRIBUTING.md](.github/CONTRIBUTING.md).
- **Баг/идея?** Откройте issue — шаблоны уже настроены.

---

## Лицензия

Код порта — **GPL-2.0** (как ядро Linux). Производные от Samsung DTB/прошивок
остаются под их собственными лицензиями и здесь не распространяются.
Подробнее: [LICENSE](LICENSE).
