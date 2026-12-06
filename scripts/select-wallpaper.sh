#!/usr/bin/env bash
set -Eeuo pipefail

WALL_DIR="$HOME/.local/share/backgrounds"
RUNTIME_DIR="${XDG_RUNTIME_DIR:-/tmp}/hypr-simple"
CONFIG="$RUNTIME_DIR/hyprpaper.conf"
mkdir -p "$RUNTIME_DIR"

command -v hyprctl >/dev/null 2>&1 || exit 1
command -v python3 >/dev/null 2>&1 || exit 1
command -v hyprpaper >/dev/null 2>&1 || exit 1

monitors="$(hyprctl monitors -j)"
HYPR_MONITORS_JSON="$monitors" python3 - "$WALL_DIR" "$CONFIG" <<'PY'
import json, pathlib, sys, tempfile, os
wall_dir = pathlib.Path(sys.argv[1]).expanduser()
target = pathlib.Path(sys.argv[2])
try:
    monitors = json.loads(os.environ["HYPR_MONITORS_JSON"])
except Exception as exc:
    raise SystemExit(f"Cannot read Hyprland monitor data: {exc}")
if not isinstance(monitors, list) or not monitors:
    raise SystemExit("Hyprland did not report any active monitors")
fallback = wall_dir / "hypr-simple.png"
if not fallback.is_file():
    raise SystemExit(f"Fallback wallpaper is missing: {fallback}")
mazda = wall_dir / "mazda-3-tcr-1600x900.webp"
blocks = []
for monitor in monitors:
    name = str(monitor.get("name", "")).strip()
    width, height = monitor.get("width"), monitor.get("height")
    if not name or not isinstance(width, int) or not isinstance(height, int):
        continue
    chosen = mazda if (width, height) == (1600, 900) and mazda.is_file() else fallback
    blocks.append("wallpaper {\n    monitor = " + name + "\n    path = " + str(chosen) + "\n    fit_mode = cover\n}")
if not blocks:
    raise SystemExit("No usable monitor entries were found")
target.parent.mkdir(parents=True, exist_ok=True)
fd, tmp = tempfile.mkstemp(prefix=".hyprpaper.", dir=target.parent, text=True)
try:
    with os.fdopen(fd, "w", encoding="utf-8") as stream:
        stream.write("splash = false\n\n" + "\n\n".join(blocks) + "\n")
        stream.flush()
        os.fsync(stream.fileno())
    os.replace(tmp, target)
finally:
    if os.path.exists(tmp):
        os.unlink(tmp)
PY

if pgrep -x hyprpaper >/dev/null 2>&1; then
    pkill -x hyprpaper
    for _ in {1..40}; do
        pgrep -x hyprpaper >/dev/null 2>&1 || break
        sleep 0.05
    done
fi
exec hyprpaper --config "$CONFIG"
