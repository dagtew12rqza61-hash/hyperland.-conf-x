# hyperland.-conf-x

Репозиторий с минимальной конфигурацией для Hyprland, Waybar и Wofi.

Этот репозиторий был очищён и заменён минимальным набором файлов:
- README.md (этот файл)
- install.sh (улучшенный установщик конфигураций)
- .gitignore
- LICENSE (MIT)

Внимание: операция была разрушительной — весь предыдущий контент ветки main был заменён единым коммитом.

Использование
------------
Скрипт install.sh предназначен для Arch-подобных систем. Он создаёт бэкапы существующих конфигураций, устанавливает пакеты (через pacman/paru/yay), пишет конфигурации в ~/.config и может включать user‑systemd юниты для waybar и nwg-dock.

Примеры:

- Просмотреть что будет сделано (dry-run):

  ./install.sh --dry-run

- Установить без запроса подтверждения (предположить Yes):

  ./install.sh --yes

- Пропустить установку пакетов (только запись конфигураций/бэкап):

  ./install.sh --skip-pkgs

- Положить бэкапы в другой каталог:

  ./install.sh --backup-dir /path/to/backups

Опции скрипта:
- --help            Показать справку
- --dry-run         Не вносить изменений, только показать что будет сделано
- --yes             Не спрашивать подтверждений
- --backup-dir DIR  Каталог для бэкапов
- --skip-pkgs       Не устанавливать пакеты
- --enable-services Включить и запустить systemd --user юниты для waybar и nwg-dock

Arch — команда для установки на хостах (без виртуалок)
-----------------------------------------------------
Если у вас реальная Arch‑система (не VM/контейнер) и вы хотите сразу установить все пакеты и применить конфигурации, выполните эту команду (скачает скрипт, сделает его исполняемым и запустит с подтверждением Yes и включением user‑сервисов):

```bash
curl -fsSL https://raw.githubusercontent.com/dagtew12rqza61-hash/hyperland.-conf-x/improve/add-shellcheck/install.sh -o /tmp/hypr-install.sh && chmod +x /tmp/hypr-install.sh && /tmp/hypr-install.sh --yes --enable-services
```

One-shot: скачать и установить конфиг и все нужные пакеты
--------------------------------------------------------
Эта команда скачает скрипт в /tmp и немедленно выполнит его от текущего пользователя. Скрипт сам вызовет sudo при необходимости для установки пакетов — рекомендуется запускать от обычного пользователя (не от root), чтобы файлы конфигурации записались в ваш $HOME:

```bash
# Скачать и сразу применить конфигурацию и установить все пакеты (рекомендуется)
curl -fsSL https://raw.githubusercontent.com/dagtew12rqza61-hash/hyperland.-conf-x/improve/add-shellcheck/install.sh -o /tmp/hypr-install.sh && chmod +x /tmp/hypr-install.sh && /tmp/hypr-install.sh --yes --enable-services
```

Если вы намеренно хотите запустить установку под root (НЕ рекомендуется — тогда конфиги попадут в /root), используйте sudo:

```bash
# Запуск от root (не рекомендуется)
sudo sh -c 'curl -fsSL https://raw.githubusercontent.com/dagtew12rqza61-hash/hyperland.-conf-x/improve/add-shellcheck/install.sh -o /tmp/hypr-install.sh && chmod +x /tmp/hypr-install.sh && /tmp/hypr-install.sh --yes --enable-services'
```

Скачать скрипт (только скачать и сохранить локально)
--------------------------------------------------
Если вы хотите просто скачать скрипт и сохранить его для последующего запуска (без немедленного выполнения), используйте одну из команд ниже.

Скачать в домашнюю директорию и сделать исполняемым (рекомендуется для ознакомления):

```bash
curl -fsSL https://raw.githubusercontent.com/dagtew12rqza61-hash/hyperland.-conf-x/improve/add-shellcheck/install.sh -o ~/hypr-install.sh && chmod +x ~/hypr-install.sh
```

Переместить в системный каталог для удобного запуска (требуется sudo):

```bash
sudo mv ~/hypr-install.sh /usr/local/bin/hypr-install && sudo chmod +x /usr/local/bin/hypr-install
```

После этого вы можете запустить скрипт локально как:

```bash
# посмотреть что будет сделано
hypr-install --dry-run

# или применить сразу
hypr-install --yes --enable-services
```

Важные замечания:
- Выполняйте команду только на Arch‑подобной системе (не в Git Bash на Windows).
- Скрипт внутри использует sudo для установки пакетов (pacman/paru/yay). Вас попросят ввести пароль при необходимости.
- Если вы хотите сначала проверить, что будет сделано, используйте флаг --dry-run вместо --yes.
- Некоторые пакеты могут быть из AUR; в таких случаях скрипт попытается использовать paru/yay. Убедитесь, что у вас есть AUR‑помощник или разрешите установку вручную.

Лицензия
--------
Проект лицензирован под MIT (см. LICENSE).

Контакты
--------
Репозиторий: https://github.com/dagtew12rqza61-hash/hyperland.-conf-x
