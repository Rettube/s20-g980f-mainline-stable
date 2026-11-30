# Прошивка на устройство

> ⚠️ Только разделы `boot`, `dtbo`, `lk3rd`, `userdata` и microSD.  
> **Никогда не трогайте S-Boot, PIT, modem, efs** — кирпич гарантирован.

## Режимы устройства

- **Download mode (Odin/Heimdall):** Выключить телефон → зажать Громкость вниз + Громкость вверх + Подключить USB.
- **Recovery:** Выключить → зажать Громкость вверх + Питание.

## Инструменты на ПК

- Heimdall: `sudo apt install heimdall-flash` (или Odin на Windows)
- adb/fastboot: `sudo apt install android-tools-adb android-tools-fastboot`

## 1. Установить lk3rd (первый раз)

lk3rd — шим-загрузчик, который даёт fastboot и позволяет загружать mainline.

```bash
# Собрать lk3rd для x1slte (из exynos990-mainline/lk3rd)
git clone https://github.com/exynos990-mainline/lk3rd.git
cd lk3rd
make x1slte_defconfig
make -j6

# Прошить в раздел boot через Heimdall
heimdall flash --BOOT lk3rd-x1slte.img --no-reboot
```

После перезагрузки телефон должен попасть в fastboot-интерфейс lk3rd (держать Громкость вниз при загрузке, или прошить в BOOT — смотрите инструкцию лк3rd).

## 2. Прошить ядро + initramfs

```bash
# Через fastboot (если lk3rd поддерживает fastboot boot)
fastboot boot boot-lk3rd.img

# Или прошить навсегда
heimdall flash --BOOT boot-lk3rd.img --no-reboot
```

## 3. Восстановление при неудаче

Если телефон не загружается:

```bash
# Прошить стоковый boot.img (предварительно сделанный дамп)
heimdall flash --BOOT stock-boot.img
```

Если lk3rd сломан — прошить lk3rd повторно или вернуться на сток через Odin (full firmware package с сайта Samsung/SamMobile).

## 4. Nura rootfs

```bash
pmbootstrap init    # выбрать устройство samsung-x1slte
pmbootstrap install --sdcard=/dev/mmcblkX   # или прошить во внутреннюю память
pmbootstrap flasher flash_kernel
pmbootstrap flasher flash_rootfs
```

Для x1slte с внутренним UFS (`/dev/sda32`) — см. этап 4 в `docs/PLAN.md`.
