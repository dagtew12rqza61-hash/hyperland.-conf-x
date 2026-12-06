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

proc_start_time() {
  local pid="$1" stat rest
  [[ "$pid" =~ ^[0-9]+$ && -r "/proc/$pid/stat" ]] || return 1
  IFS= read -r stat < "/proc/$pid/stat" || return 1
  rest="${stat##*) }"
  local -a fields
  read -r -a fields <<< "$rest"
  (("${#fields[@]}" >= 20)) || return 1
  printf '%s' "${fields[19]}"
}

printf '  Lock\n  Suspend\n󰍃  Log out\n  Reboot\n  Power off\n' > "$options_file"

exec 9>>"$lock_file"
flock -x 9

if [[ -s "$pid_file" ]]; then
  read -r old_pid old_start < "$pid_file" || true
  current_start=""
  if [[ "${old_pid:-}" =~ ^[0-9]+$ && "${old_start:-}" =~ ^[0-9]+$ ]]; then
    current_start="$(proc_start_time "$old_pid" 2>/dev/null || true)"
  fi
  if [[ -n "$current_start" && "$current_start" == "$old_start" ]]; then
    kill -TERM "$old_pid" 2>/dev/null || true
    for _ in {1..30}; do
      current_start="$(proc_start_time "$old_pid" 2>/dev/null || true)"
      [[ "$current_start" != "$old_start" ]] && break
      sleep 0.025
    done
    current_start="$(proc_start_time "$old_pid" 2>/dev/null || true)"
    if [[ "$current_start" == "$old_start" ]]; then
      kill -KILL "$old_pid" 2>/dev/null || true
    fi
    rm -f "$pid_file"
    flock -u 9
    exit 0
  fi
  rm -f "$pid_file"
fi

( exec wofi --dmenu --prompt 'ПИТАНИЕ' --width 320 --lines 5 --key-cancel Escape ) < "$options_file" > "$selection_file" 2>/dev/null &
pid=$!
start_time=""
for _ in {1..100}; do
  start_time="$(proc_start_time "$pid" 2>/dev/null || true)"
  [[ -n "$start_time" ]] && break
  kill -0 "$pid" 2>/dev/null || break
  sleep 0.01
done
if [[ -z "$start_time" ]]; then
  flock -u 9
  wait "$pid" || true
  exit 1
fi
printf '%s %s\n' "$pid" "$start_time" > "$pid_file.tmp.$$"
mv -f "$pid_file.tmp.$$" "$pid_file"
flock -u 9
wait "$pid" || true

flock -x 9
read -r saved_pid saved_start < "$pid_file" 2>/dev/null || true
if [[ "${saved_pid:-}" == "$pid" && "${saved_start:-}" == "$start_time" ]]; then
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
