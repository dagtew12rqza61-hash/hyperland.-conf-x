#!/usr/bin/env bash
set -Eeuo pipefail

for cmd in wofi flock; do
  command -v "$cmd" >/dev/null 2>&1 || exit 127
done

runtime_dir="${XDG_RUNTIME_DIR:-${TMPDIR:-/tmp}}/hypr-simple"
mkdir -p "$runtime_dir"
chmod 700 "$runtime_dir"
pid_file="$runtime_dir/power-menu.pid"
lock_file="$runtime_dir/power-menu.lock"
options_file="$(mktemp "$runtime_dir/power-options.XXXXXX")"
selection_file="$(mktemp "$runtime_dir/power-selection.XXXXXX")"
cleanup() { rm -f "$options_file" "$selection_file"; }
trap cleanup EXIT

printf '  Lock\n  Suspend\n󰍃  Log out\n  Reboot\n  Power off\n' > "$options_file"

exec 9>>"$lock_file"
flock -x 9

if [[ -s "$pid_file" ]]; then
  old_pid="$(<"$pid_file")"
  if [[ "$old_pid" =~ ^[0-9]+$ ]] && kill -0 "$old_pid" 2>/dev/null && [[ "$(basename "$(readlink -f "/proc/$old_pid/exe" 2>/dev/null || true)")" == "wofi" ]]; then
    kill -TERM "$old_pid" 2>/dev/null || true
    rm -f "$pid_file"
    exit 0
  fi
  rm -f "$pid_file"
fi

wofi --dmenu --prompt 'ПИТАНИЕ' --width 320 --lines 5 < "$options_file" > "$selection_file" 2>/dev/null &
pid=$!
printf '%s\n' "$pid" > "$pid_file"
flock -u 9
wait "$pid" || true

flock -x 9
if [[ -s "$pid_file" && "$(<"$pid_file")" == "$pid" ]]; then
  rm -f "$pid_file"
fi
flock -u 9

choice="$(<"$selection_file")"
case "$choice" in
  *Lock*) hyprlock ;;
  *Suspend*) systemctl suspend ;;
  *"Log out"*) hyprctl dispatch exit ;;
  *Reboot*) systemctl reboot ;;
  *"Power off"*) systemctl poweroff ;;
esac
