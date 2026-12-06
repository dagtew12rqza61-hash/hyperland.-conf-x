#!/usr/bin/env bash
set -Eeuo pipefail

for cmd in wofi flock; do
  command -v "$cmd" >/dev/null 2>&1 || exit 127
done

runtime_dir="${XDG_RUNTIME_DIR:-${TMPDIR:-/tmp}}/hypr-simple"
mkdir -p "$runtime_dir"
chmod 700 "$runtime_dir"
pid_file="$runtime_dir/app-menu.pid"
lock_file="$runtime_dir/app-menu.lock"
exec 9>>"$lock_file"
flock -x 9

if [[ -s "$pid_file" ]]; then
  old_pid="$(<"$pid_file")"
  if [[ "$old_pid" =~ ^[0-9]+$ ]] && kill -0 "$old_pid" 2>/dev/null && [[ "$(ps -p "$old_pid" -o comm= 2>/dev/null | tr -d ' ')" == "wofi" ]]; then
    kill -TERM "$old_pid" 2>/dev/null || true
    rm -f "$pid_file"
    exit 0
  fi
  rm -f "$pid_file"
fi

wofi --show drun --allow-images --image-size 32 --key-cancel Escape </dev/null >/dev/null 2>&1 &
pid=$!
printf '%s\n' "$pid" > "$pid_file"
flock -u 9
wait "$pid" || true

flock -x 9
if [[ -s "$pid_file" && "$(<"$pid_file")" == "$pid" ]]; then
  rm -f "$pid_file"
fi
