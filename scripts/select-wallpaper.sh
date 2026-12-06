#!/usr/bin/env bash
set -Eeuo pipefail

readonly UID_NUM="$(id -u)"
if [[ -n "${XDG_RUNTIME_DIR:-}" ]]; then
    readonly RUNTIME_DIR="${XDG_RUNTIME_DIR}/hypr-simple"
else
    readonly RUNTIME_DIR="${TMPDIR:-/tmp}/hypr-simple-${UID_NUM}"
fi
readonly WALL_DIR="$HOME/.local/share/backgrounds"
readonly CONFIG="$RUNTIME_DIR/hyprpaper.conf"
readonly LOCK="$RUNTIME_DIR/wallpaper.lock"
readonly LOG="$RUNTIME_DIR/wallpaper.log"

log() { printf '[hypr-simple-wallpaper] %s\n' "$*" >&2; }
fail() { log "ERROR: $*"; exit 1; }

[[ -n "${HYPRLAND_INSTANCE_SIGNATURE:-}" ]] || fail "not running inside a Hyprland session"
for cmd in hyprctl hyprpaper python3 flock pgrep pkill stat chmod; do
    command -v "$cmd" >/dev/null 2>&1 || fail "required command not found: $cmd"
done

mkdir -p -- "$RUNTIME_DIR"
[[ ! -L "$RUNTIME_DIR" && -d "$RUNTIME_DIR" ]] || fail "unsafe runtime directory: $RUNTIME_DIR"
[[ "$(stat -c '%u' -- "$RUNTIME_DIR")" == "$UID_NUM" ]] || fail "runtime directory is not owned by the current user"
chmod 700 -- "$RUNTIME_DIR"
: >> "$LOG"
chmod 600 -- "$LOG"
mkdir -p -- "$WALL_DIR"

exec 9>"$LOCK"
flock -n 9 || exit 0

monitors="$(hyprctl monitors -j 2>>"$LOG")" || fail "hyprctl could not query monitors"
[[ -n "$monitors" ]] || fail "Hyprland returned empty monitor data"
export HYPR_MONITORS_JSON="$monitors"

python3 - "$WALL_DIR" "$CONFIG" <<'PY'
import json
import os
import pathlib
import tempfile
import sys

wall_dir = pathlib.Path(sys.argv[1])
target = pathlib.Path(sys.argv[2])
try:
    monitors = json.loads(os.environ["HYPR_MONITORS_JSON"])
except (KeyError, json.JSONDecodeError) as exc:
    raise SystemExit(f"Invalid monitor JSON: {exc}")
if not isinstance(monitors, list) or not monitors:
    raise SystemExit("Hyprland reported no active monitors")

fallback = wall_dir / "hypr-simple.png"
mazda = wall_dir / "mazda-3-tcr-1600x900.webp"
if not fallback.is_file() or fallback.stat().st_size == 0:
    raise SystemExit(f"Fallback wallpaper is missing or empty: {fallback}")

def config_value(value):
    return str(value).replace("\\", "\\\\").replace("\n", "").replace("\r", "").replace(",", "\\,")

blocks = []
seen = set()
for index, monitor in enumerate(monitors):
    if not isinstance(monitor, dict):
        raise SystemExit(f"Invalid monitor entry at index {index}")
    name = monitor.get("name")
    width, height = monitor.get("width"), monitor.get("height")
    if not isinstance(name, str) or not name or any(ord(char) < 32 or ord(char) == 127 for char in name):
        raise SystemExit(f"Invalid monitor name at index {index}")
    if name in seen:
        raise SystemExit(f"Duplicate monitor name: {name}")
    if not isinstance(width, int) or isinstance(width, bool) or not isinstance(height, int) or isinstance(height, bool):
        raise SystemExit(f"Invalid resolution for monitor: {name}")
    if width <= 0 or height <= 0:
        raise SystemExit(f"Non-positive resolution for monitor: {name}")
    selected = mazda if (width, height) == (1600, 900) and mazda.is_file() and mazda.stat().st_size > 0 else fallback
    blocks.append(
        "wallpaper {\n"
        f"    monitor = {config_value(name)}\n"
        f"    path = {config_value(selected)}\n"
        "    fit_mode = cover\n"
        "}"
    )
    seen.add(name)

if not blocks:
    raise SystemExit("No valid monitor entries were found")
target.parent.mkdir(parents=True, exist_ok=True)
fd, temporary = tempfile.mkstemp(prefix=".hyprpaper.", dir=target.parent, text=True)
try:
    with os.fdopen(fd, "w", encoding="utf-8") as stream:
        stream.write("splash = false\n\n" + "\n\n".join(blocks) + "\n")
        stream.flush()
        os.fsync(stream.fileno())
    os.replace(temporary, target)
    directory_fd = os.open(target.parent, os.O_RDONLY | getattr(os, "O_DIRECTORY", 0))
    try:
        os.fsync(directory_fd)
    finally:
        os.close(directory_fd)
except BaseException:
    try:
        os.unlink(temporary)
    except FileNotFoundError:
        pass
    raise
PY

if pgrep -u "$UID_NUM" -x hyprpaper >/dev/null 2>&1; then
    pkill -u "$UID_NUM" -x hyprpaper 2>>"$LOG" || true
    for _ in {1..40}; do
        pgrep -u "$UID_NUM" -x hyprpaper >/dev/null 2>&1 || break
        sleep 0.05
    done
    pgrep -u "$UID_NUM" -x hyprpaper >/dev/null 2>&1 && fail "existing hyprpaper process for this user did not stop"
fi

log "Applying wallpaper configuration: $CONFIG"
exec hyprpaper --config "$CONFIG" >>"$LOG" 2>&1
