# HYPR SIMPLE — RED GRAPHITE

Лёгкий и аккуратный рабочий стол Hyprland для Arch Linux и совместимых систем.

## Возможности
- Красно-графитовая тема, собственные обои и SVG-иконки.
- Waybar, меню Wofi, центр уведомлений SwayNC.
- Анимации, скругления, лёгкое размытие и красная подсветка активного окна.
- Русский, украинский и английский интерфейс.
- Установщик с резервными копиями и предварительным просмотром.

## Установка
Запускайте от обычного пользователя, не через sudo:

```bash
git clone https://github.com/dagtew12rqza61-hash/hyperland.-conf-x.git
cd hyperland.-conf-x
./install.sh --lang ru
```

Сменить язык: `hypr-simple-set-language ru`, `hypr-simple-set-language uk`, `hypr-simple-set-language en` или `hypr-simple-set-language auto`.

Проверка: `./install.sh --dry-run`. Без установки пакетов: `./install.sh --skip-packages`.

## Горячие клавиши
- Super+Enter — терминал; Super+E — файлы; Super+D — меню приложений.
- Super+Q — закрыть окно; Super+L — блокировка.
- Super+Shift+S — снимок экрана; Super+B — уведомления.
- Super+Shift+E — меню питания.

Резервные копии: `~/.local/share/hypr-simple-backup/`.

## Лицензия
MIT
