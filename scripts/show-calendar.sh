#!/usr/bin/env bash
set -Eeuo pipefail
if ! command -v zenity >/dev/null 2>&1; then
  command -v notify-send >/dev/null 2>&1 && notify-send "HYPR SIMPLE" "Для календаря установите пакет zenity."
  exit 1
fi
today="$(date +%Y-%m-%d)"
day="$(date +%-d)"
month="$(date +%-m)"
year="$(date +%Y)"
export LC_TIME="${LC_TIME:-${LANG:-C.UTF-8}}"
selected="$(zenity --calendar --title="Календарь" --text="Сегодня: $(date '+%A, %d %B %Y')" --day="$day" --month="$month" --year="$year" --date-format="%Y-%m-%d" --width=390 --height=360 2>/dev/null)" || exit 0
if [[ -n "$selected" ]] && command -v notify-send >/dev/null 2>&1; then
  if [[ "$selected" == "$today" ]]; then
    notify-send "Календарь" "Сегодня, $selected"
  else
    notify-send "Выбрана дата" "$selected"
  fi
fi
