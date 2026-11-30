# Инструкция по сборке mainline Linux + Nura для Samsung Galaxy S20 4G (SM-G980F, x1slte)

## ⚠️ Важное предупреждение

- **Только разделы `boot`, `dtbo`, `lk3rd`, `userdata` и microSD** прошиваются в этом процессе.
- **Никогда не трогайте S-Boot, PIT, modem, efs** — неправильная прошивка гарантированно "кирпичит" устройство (полная прошивка Odin требуется).
- Knox-счетчик сгорает безвозвратно при разблокировке/прошивке нестоковых загрузчиков.
- x1slte имеет **8 ГБ RAM**, отличиться от x1s (12 ГБ) — не копируйте DTS слепо с x1s.

---

## 1. Предварительные требования (хост-машина)

### Операционная система
- Linux x86_64 (Ubuntu/Debian рекомендуется) или arm64
- Минимальная версия: 20.04 LTS

### Установка пакетов
```bash
sudo apt-get update
sudo apt-get install -y \
    gcc-aarch64-linux-gnu \
    make \
    bc \
    bison \
    flex \
    libssl-dev \
    device-tree-compiler \
    git \
    heimdall-flash \
    android-tools-adb \
    android-tools-fastboot
```

### Дополнительно (опционально)
- `qemu-user` — для эмуляции на хосте
- `ccache` — ускорение сборки ядра
- `lsb-release` — для идентификации версии Android

---

## 2. Клонирование и подготовка репозитория

```bash
git clone https://github.com/Rettube/s20-g980f-mainline-stable.git
cd s20-g980f-mainline-stable
```

Репозиторий содержит:
- `kernel/linux990/` — клон ядра stable v7.3.6 (создаётся скриптом, в git не хранится)
- `dts/exynos990-x1slte.dts` — Device Tree Source
- `config/linux990-x1slte.config` — фрагмент конфигурации ядра
- `kernel/patches/` — набор патчей (UFS, ACPM, Panfrost G77)
- `bootloader/lk3rd/` — шim-загрузчик lk3rd
- `tools/` — вспомогательные скрипты
- `pmaports/` — пакеты postmarketOS/Nura
- `docs/` — документация

---

## 3. Сборка ядра

### 3.1 Настройка конфигурации
```bash
chmod +x kernel/build.sh
./kernel/build.sh
```

Что делает скрипт `kernel/build.sh`:
1. Клонирует стабильное ядро `v7.3.6` с `kernel.org` (переопределяется `KERNEL_REF=...`)
2. Накладывает патчи из `kernel/patches/` — только если они применяются чисто (`git apply --check`)
3. Использует апстримный `exynos990-x1slte.dts` (в v7.3.6 он полный); `dts/` — резервный вариант
4. Применяет фрагмент конфига из `config/linux990-x1slte.config`
5. Собирает `Image` + `dtbs`; модули — опционально (`MODULES=1`)

### 3.2 Ручная сборка (если нужно)
```bash
cd kernel/linux990

# Применить конфиг-фрагмент к дефолтному конфигу
make ARCH=arm64 CROSS_COMPILE=aarch64-linux-gnu- defconfig

# Применить файл-фрагмент
cp ../config/linux990-x1slte.config .config
make ARCH=arm64 CROSS_COMPILE=aarch64-linux-gnu- olddefconfig

# Дополнительно: включить меню-конфигурацию
make ARCH=arm64 CROSS_COMPILE=aarch64-linux-gnu- menuconfig
```

### 3.3 Компиляция
```bash
# Собрать Image + dtbs (без modules, быстрее)
make ARCH=arm64 CROSS_COMPILE=aarch64-linux-gnu- -j$(nproc) Image dtbs

# Или через скрипт (модули опционально):
./kernel/build.sh            # Image + dtbs
MODULES=1 ./kernel/build.sh  # Image + dtbs + modules
```

### 3.4 Проверка DTB
```bash
dtc -I dtb -O dts -o /tmp/x1slte.check.dts \
  kernel/linux990/arch/arm64/boot/dts/exynos/exynos990-x1slte.dtb
grep -q "Samsung Galaxy S20" /tmp/x1slte.check.dts && echo "DTB: OK" || echo "DTB: WARNING"
```

---

## 4. Упаковка boot-образа (для lk3rd)

```bash
chmod +x tools/build-image.sh

# Синтаксис: build-image.sh Image DTB initramfs output.img
./tools/build-image.sh \
  kernel/linux990/arch/arm64/boot/Image \
  kernel/linux990/arch/arm64/boot/dts/exynos/exynos990-x1slte.dtb \
  initramfs.img \
  boot-x1slte.img
```

**Результат**: `boot-x1slte.img` — packed образ для flashing через Heimdall.

### Содержимое скрипта `tools/build-image.sh`
- Использует `mkbootimg v2` для создания контейнера
- Образ содержит: Kernel (Image.gz) + DTB + ramdisk (initramfs)
- Формат совместим с lk3rd/uniLoader

---

## 5. Прошивка через Heimdall (когда устройство доступно)

### 5.1 Подготовка к прошивке

#### Включение Download mode
1. Выключите телефон полностью
2. Удерживайте кнопки: **Громкость вниз + Громкость вверх**
3. Подключите USB-кабель к ПК
4. Пусть телефон загрузится в Download mode (синий экран)

#### Проверка соединения
```bash
heimdall print-pit
heimdall detect
# Expected: Device found in Download mode
```

### 5.2 Прошивка boot-образа lk3rd

```bash
chmod +x tools/flash-z3s-style.sh

# Прошить только boot + dtbo разделы
./tools/flash-z3s-style.sh boot-x1slte.img
```

**Скрипт `tools/flash-z3s-style.sh` делает:**
- `heimdall flash --BOOT boot-x1slte.img --no-reboot`
- `heimdall flash --dtbo x1slte.dtb --no-reboot`
- (можно прошивать lk3rd отдельно, см. ниже)

### 5.3 Прошивка lk3rd (первый раз или обновление)

```bash
# Сначала соберите lk3rd (см. docs/FLASH.md)
git clone https://github.com/exynos990-mainline/lk3rd.git
cd lk3rd
make x1slte_defconfig
make -j6

# Прошить lk3rd в раздел boot
heimdall flash --BOOT lk3rd-x1slte.img --no-reboot
```

После прошивки lk3rd телефон должен показать fastboot-интерфейс при удержании **Громкости вниз** при включении.

### 5.4 Быстрая загрузка (fastboot boot)
```bash
# Если lk3rd уже прошит и работает:
fastboot boot boot-x1slte.img

# Или через лк3rd интерфейс:
fastboot boot <путь к образу>
```

---

## 6. Последующие шаги (bring-up)

После успешной прошивки и загрузки в lk3rd:

### 6.1 USB-консоль и сеть
```bash
# Подключить RNDIS network
adb usb

# Или через эксплойт lk3rd fastboot
fastdown usb
```

### 6.2 Проверка базового функционала
- **Display**: simplefb должен работать (проверьте `dmesg`)
- **Touch**: через S2DOS05/PMIC регистры (требует дампов из `survey.sh`)
- **UFS**: корневая файловая система должна mountingться
- **Wi-Fi**: brcmfmac (требует host_cap патч)

### 6.3 Полный pmOS/Nura install
```bash
pmbootstrap init    # выбрать устройство samsung-x1slte
pmbootstrap install --sdcard=/dev/mmcblkX
# или прошивка во внутреннюю память UFS
pmbootstrap flasher flash_kernel
pmbootstrap flasher flash_rootfs
```

---

## 7. Устранение неполадок

### 7.1 телефон не загружается
1. Прошить стоковый `boot.img` через Heimdall:
   ```bash
   heimdall flash --BOOT stock-boot.img
   ```
2. Если lk3rd сломан — прошить lk3rd повторно или вернуться на сток через Odin (полный firmware package с сайта Samsung/SamMobile).

### 7.2 Kernel panic при boot
- Проверьте, что DTB адреса соответствуют реальному hardware
- Убедитесь, что `initramfs` содержит необходимые драйверы
- Проверьте `dmesg` через USB-консоль или лог lk3rd

### 7.3 Сломан Knox-счетчик
- Это необратимо. Функции Knox (Samsung Pay, Secure Folder) перестанут работать.
- При обнаружении при гарантийном ремонте ложь о состоянии Knox не рекомендуется.

---

## 8. Где взять help

- **Документация**: `docs/BUILD.md`, `docs/FLASH.md`, `docs/HARDWARE.md`, `docs/PLAN.md`
- **CI/build logs**: `.github/workflows/ci.yml` — быстрые проверки на каждый push; полная сборка ядра — вручную (`build.yml`, workflow_dispatch)
- **Issue tracker**: `.github/ISSUE_TEMPLATE/hardware_dump.yml` — для Submission дампов с устройства
- **IRC/Telegram**: сообщество mainline Linux Exynos портов

---

## Чек-лист перед началом

- [ ] Linux хост-машина с `gcc-aarch64-linux-gnu`
- [ ] Разблокирован bootloader (ODM unlock в dev-меню)
- [ ] Сделан полный бэкап пользовательских данных
- [ ] Heimdall установлен и распознан устройство в Download mode
- [ ] Номер сборки устройства проверен (5-й символ с конца ≤ 9 для прошивки кастомных загрузчиков)
- [ ] Репозиторий `s20-g980f-linuxbuild` клонирован
- [ ] Дампы `boot`, `dtbo`, `vbmeta` сняты с устройства (на всякий случай)