#!/usr/bin/env bash
set -Eeuo pipefail

notify() {
  if command -v notify-send >/dev/null 2>&1; then
    notify-send --app-name="HYPR SIMPLE" "$1" "$2" || true
  fi
}

for cmd in hyprctl wofi python3 flock; do
  if ! command -v "$cmd" >/dev/null 2>&1; then
    notify "Меню окон" "Не найдена команда: $cmd"
    exit 127
  fi
done

log_dir="${XDG_STATE_HOME:-$HOME/.local/state}/hypr-simple"
mkdir -p "$log_dir"
log_file="$log_dir/window-menu.log"
exec 9>>"$log_file"
flock -n 9 || exit 0

active_json="$(hyprctl -j activewindow 2>>"$log_file")" || {
  notify "Меню окон" "Hyprland не ответил. Подробности: $log_file"
  exit 1
}
target="$(python3 -c 'import json,sys; d=json.load(sys.stdin); print(d.get("address","") if d.get("mapped",True) else "")' <<<"$active_json")"
floating="$(python3 -c 'import json,sys; print("1" if json.load(sys.stdin).get("floating",False) else "0")' <<<"$active_json")"

if [[ -z "$target" || ! "$target" =~ ^0x[[:xdigit:]]+$ ]]; then
  notify "Меню окон" "Нет активного окна приложения. Сначала выберите окно."
  exit 0
fi

window="address:$target"

choice="$(
  printf '%s\n' \
    "Переключить плавающий режим" \
    "Развернуть / восстановить" \
    "Закрепить / открепить окно" \
    "Переместить на рабочий стол 1" \
    "Переместить на рабочий стол 2" \
    "Переместить на рабочий стол 3" \
    "Переместить на рабочий стол 4" \
    "Переместить на рабочий стол 5" \
    "Закрыть это окно" \
    "Отмена" |
    wofi --dmenu --prompt "ОКНО · ДЕЙСТВИЯ" --width 410 --height 440 --location center --cache-file /dev/null --key-cancel Escape
)" || exit 0
[[ -n "$choice" && "$choice" != "Отмена" ]] || exit 0

dispatch_lua() {
  local expression="$1"
  local output
  if ! output="$(hyprctl dispatch "$expression" 2>&1)"; then
    printf '%s | %s | %s\n' "$(date -Is)" "$expression" "$output" >&9
    notify "Меню окон: ошибка" "$output"
    return 1
  fi
  if grep -Eqi '(^|[[:space:]])(invalid|not found|failed|error):?|expected a dispatcher' <<<"$output"; then
    printf '%s | %s | %s\n' "$(date -Is)" "$expression" "$output" >&9
    notify "Меню окон: ошибка" "$output"
    return 1
  fi
}

case "$choice" in
  "Закрыть это окно")
    dispatch_lua "hl.dsp.window.close({ window = '$window' })"
    ;;
  "Переключить плавающий режим")
    dispatch_lua "hl.dsp.window.float({ window = '$window' })"
    ;;
  "Развернуть / восстановить")
    dispatch_lua "hl.dsp.window.fullscreen({ window = '$window' })"
    ;;
  "Закрепить / открепить окно")
    if [[ "$floating" != "1" ]]; then
      dispatch_lua "hl.dsp.window.float({ window = '$window', action = 'on' })"
    fi
    dispatch_lua "hl.dsp.window.pin({ window = '$window' })"
    ;;
  "Переместить на рабочий стол 1")
    dispatch_lua "hl.dsp.window.move({ workspace = '1', window = '$window' })"
    ;;
  "Переместить на рабочий стол 2")
    dispatch_lua "hl.dsp.window.move({ workspace = '2', window = '$window' })"
    ;;
  "Переместить на рабочий стол 3")
    dispatch_lua "hl.dsp.window.move({ workspace = '3', window = '$window' })"
    ;;
  "Переместить на рабочий стол 4")
    dispatch_lua "hl.dsp.window.move({ workspace = '4', window = '$window' })"
    ;;
  "Переместить на рабочий стол 5")
    dispatch_lua "hl.dsp.window.move({ workspace = '5', window = '$window' })"
    ;;
esac
