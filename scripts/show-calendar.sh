#!/usr/bin/env bash
set -Eeuo pipefail
if ! command -v zenity >/dev/null 2>&1; then
  command -v notify-send >/dev/null 2>&1 && notify-send "HYPR SIMPLE" "Календарь требует zenity. Обновите проект и установите зависимости."
  exit 1
fi
today="$(date +%Y-%m-%d)"
locale="${LC_TIME:-ru_RU.UTF-8}"
export LC_ALL="$locale"
selected="$(zenity --calendar --title="Календарь" --text="Сегодня: $(date '+%A, %d %B %Y')" --date-format="%Y-%m-%d" --width=370 --height=330 2>/dev/null)" || exit 0
if [[ -n "$selected" ]] && command -v notify-send >/dev/null 2>&1; then
  if [[ "$selected" == "$today" ]]; then
    notify-send "Календарь" "Сегодня, $selected"
  else
    notify-send "Выбрана дата" "$selected"
  fi
fi
