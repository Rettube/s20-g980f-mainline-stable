# Aппаратная карта Samsung Galaxy S20 4G (SM-G980F, x1slte)

Этот файл заполняется по мере снятия дампов с устройства. Источники:
- stock DTB/DTBO из раздела `dtbo` (декомпилировать через `dtc -I dtb -O dts`)
- vendor ядро 4.19.87 от Samsung (opensource.samsung.com)
- `tools/survey.sh` (запускается на устройстве через adb)

## Состав железа (из открытых источников, требует верификации)

| Компонент | Ожидается | Статус | Источник |
|-----------|-----------|--------|----------|
| SoC | Exynos 990 (exynos9830) | ✅ known | LineageOS wiki |
| RAM | 8 ГБ | ✅ known | phonemore.com |
|_STORAGE_ | UFS 3.0, 128 ГБ | ✅ known | upstream DTS x1slte |
| Дисплей | Dynamic AMOLED 1440×3200, 120 Гц (только FHD) | ⚠️ panel unknown | phonemore.com |
| Панель | s6e3hab "hubble3" (как z3s?) | ⚠️ | z3s devlog |
| Тач | Y79A / s6sy761 через S2DOS05 | ⚠️ | z3s devlog |
| PMIC | S2MPS19 + S2MPS22 | ⚠️ | z3s devlog |
| Зарядник | MAX77705 | ⚠️ | z3s devlog |
| Wi-Fi | BCM4375 (PCIe) | ⚠️ | z3s devlog (S20 Ultra) |
| Bluetooth | BCM4375 (UART1) | ⚠️ | z3s devlog |
| Модем | Samsung Shannon | ❌ не изучено | |
| Камеры | 12 MP + 64 MP + 12 MP | ❌ не поддерживается mainline | |

## Дампы, которые нужно снять

1. `adb shell su -c "dd if=/dev/block/by-name/boot of=/sdcard/boot.img"`
2. `adb shell su -c "dd if=/dev/block/by-name/dtbo of=/sdcard/dtbo.img"`
3. `adb shell su -c "dd if=/dev/block/by-name/vbmeta of=/sdcard/vbmeta.img"`
4. `adb pull /sdcard/boot.img ./` и т.д.
5. `dtc -I dtb -O dts -o boot.dts boot.img` (или извлечь DTB из загрузчика)
6. Запустить `tools/survey.sh` на устройстве

## Ревизия платы

S-LK сверяет `androidboot.revision` с окнами в записях DTBO. Нужно узнать свою ревизию:
- `getprop ro.hardware` или `getprop androidboot.revision`
- На z3s была ревизия 23 (0x17), активный dtbo_idx = 8
