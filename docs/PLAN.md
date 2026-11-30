# План портирования mainline Linux + Nura на SM-G980F (x1slte)

## Этап 0 — Проверка возможности (неделя 0)

1. Убедиться, что `Для разработчиков → Разблокировка OEM` доступна.
2. Записать номер сборки; 5-й символ с конца = версия загрузчика (должна быть ≤ 9).
3. Сделать полный бэкап пользовательских данных (разблокировка стереет всё).
4. Установить Heimdall (Linux) или Odin (Windows) на ПК.
5. Установить adb/fastboot, включить отладку по USB.

## Этап 1 — Дампы и аппаратная карта (неделя 1)

1. Снять дампы `boot`, `dtbo`, `vbmeta`, `super` с устройства.
2. Декомпилировать DTB/DTBO → `docs/HARDWARE.md` заполняется адресами дисплея, тача, PMIC, пинов.
3. Запустить `tools/survey.sh`, собрать clocks/regulators/i2c.
4. Определить ревизию платы и активный dtbo overlay.

## Этап 2 — Ядро и Device Tree (недели 2-4)

1. Клонировать `exynos990-mainline/linux` (основа, уже содержит x1slte DTS).
2. Наложить `patches/` (UFS quirk, ACPM/S2MPS19, Panfrost G77, simpledrm, dwc3).
3. Дописать `dts/exynos990-x1slte.dts`: память (8 ГБ), USB, UFS, microSD, ключи, дисплей, тач.
4. Собрать ядро: `make ARCH=arm64 CROSS_COMPILE=aarch64-linux-gnu- defconfig` + фрагмент из `config/`.
5. Проверить загрузку initramfs на устройстве (через lk3rd/uniLoader).

## Этап 3 — Загрузочная цепочка (неделя 4-5)

1. Собрать lk3rd (exynos990-mainline/lk3rd) для x1slte.
2. Прошить lk3rd в `boot` через Heimdall (режим Download).
3. Проверить fastboot-интерфейс lk3rd.
4. Собрать uniLoader с ядром+DTB+initramfs.
5. Прошить через `deploy-z3s-uniloader.sh` (адаптировать под x1slte).

## Этап 4 — Nura device-апорт (неделя 5-6)

1. `pmaports/device/testing/device-samsung-x1slte/` — уже создан (deviceinfo, APKBUILD).
2. `pmaports/device/testing/linux-postmarketos-exynos990/` — ядерный aport (базируется на существующем exynos9820, но с конфигом x1slte).
3. Проверить `pmbootstrap deviceinfo_parse samsung-x1slte`.
4. Собрать `pmbootstrap install --sdcard=/dev/mmcblkX` или прошивка во внутреннюю память.

## Этап 5 — Первая загрузка и отладка (неделя 6-8)

1. USB-консоль (ACM gadget) + сетевой гаджет (RNDIS) — путь восстановления.
2. simplefb → экран работает.
3. Тач через S2DOS05.
4. UFS как root (`/dev/sda32`).
5. Wi-Fi (brcmfmac + host_cap патч).

## Этап 6 — Доводка (недели 8+)

1. Полноценный DRM/KMS дисплей (exynos990-dpu, как на r8s).
2. 120 Гц только при FHD 1080×2400 (панель не тянет 120 Гц на WQHD).
3. Звук (ABOX Calliope DSP — сложная задача, на z3s ещё не решена).
4. CPU DVFS, терморегуляция.
5. Модем, камеры, датчики — долгосрочно.

## Риски

- Knox сгорает безвозвратно.
- Неверная прошивка загрузочных разделов = кирпич (требуется Odin + сток).
- Нет даташитов Samsung — много обратного инжиниринга.
- x1slte (8 ГБ RAM) ≠ x1s (12 ГБ RAM) — нельзя слепо копировать DTS.
