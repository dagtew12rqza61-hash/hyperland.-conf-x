#!/usr/bin/env bash
set -Eeuo pipefail

notify() {
  if command -v notify-send >/dev/null 2>&1; then
    notify-send --app-name="HYPR SIMPLE" "$1" "$2" || true
  fi
}

if ! command -v zenity >/dev/null 2>&1; then
  notify "Календарь" "Не найден Zenity. Установите пакет zenity."
  exit 127
fi

day="$(date +%-d)"
month="$(date +%-m)"
year="$(date +%Y)"
today="$(date +%Y-%m-%d)"

export LANGUAGE="ru:ru_RU"
export GTK_THEME="Adwaita:dark"
unset LC_ALL

if command -v locale >/dev/null 2>&1; then
  ru_locale="$(locale -a 2>/dev/null | awk 'tolower($0)=="ru_ru.utf8" || tolower($0)=="ru_ru.utf-8" {print; exit}')"
  if [[ -n "$ru_locale" ]]; then
    export LC_TIME="$ru_locale"
    export LC_MESSAGES="$ru_locale"
  else
    locale_dir="$HOME/.local/share/locale"
    mkdir -p "$locale_dir"
    if command -v localedef >/dev/null 2>&1 && [[ -r /usr/share/i18n/locales/ru_RU && -r /usr/share/i18n/charmaps/UTF-8.gz ]]; then
      localedef --no-archive -i ru_RU -f UTF-8 "$locale_dir/ru_RU.UTF-8" >/dev/null 2>&1 || true
    fi
    if [[ -f "$locale_dir/ru_RU.UTF-8/LC_TIME" ]]; then
      export LOCPATH="$locale_dir"
      export LC_TIME="ru_RU.UTF-8"
      export LC_MESSAGES="ru_RU.UTF-8"
    else
      export LC_TIME="${LANG:-C.UTF-8}"
      notify "Календарь" "Не удалось создать ru_RU.UTF-8. Установите русскую локаль системы."
    fi
  fi
fi

selected="$(
  zenity --calendar \
    --title="Календарь" \
    --text="Сегодня: $(date '+%A, %d %B %Y')" \
    --day="$day" \
    --month="$month" \
    --year="$year" \
    --date-format="%Y-%m-%d" \
    --ok-label="Выбрать" \
    --cancel-label="Закрыть" \
    --width=420 \
    --height=380
)" || exit 0

if [[ -n "$selected" ]]; then
  if [[ "$selected" == "$today" ]]; then
    notify "Календарь" "Сегодня: $selected"
  else
    notify "Выбрана дата" "$selected"
  fi
fi
