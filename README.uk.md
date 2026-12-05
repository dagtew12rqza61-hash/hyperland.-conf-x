# HYPR SIMPLE — RED GRAPHITE

Легкий і охайний робочий стіл Hyprland для Arch Linux та сумісних систем.

## Можливості
- Червоно-графітова тема, власні шпалери та SVG-іконки.
- Waybar, меню Wofi, центр сповіщень SwayNC.
- Анімації, заокруглення, легке розмиття та червоне підсвічування активного вікна.
- Український, російський та англійський інтерфейс.
- Інсталятор із резервними копіями та попереднім переглядом.

## Встановлення
Запускайте від звичайного користувача, не через sudo:

```bash
git clone https://github.com/dagtew12rqza61-hash/hyperland.-conf-x.git
cd hyperland.-conf-x
./install.sh --lang uk
```

Змінити мову: `hypr-simple-set-language uk`, `hypr-simple-set-language ru`, `hypr-simple-set-language en` або `hypr-simple-set-language auto`.

Перевірка: `./install.sh --dry-run`. Без встановлення пакунків: `./install.sh --skip-packages`.

## Гарячі клавіші
- Super+Enter — термінал; Super+E — файли; Super+D — меню програм.
- Super+Q — закрити вікно; Super+L — блокування.
- Super+Shift+S — знімок екрана; Super+B — сповіщення.
- Super+Shift+E — меню живлення.

Резервні копії: `~/.local/share/hypr-simple-backup/`.

## Ліцензія
MIT
