#!/usr/bin/env bash
set -Eeuo pipefail
ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
bash -n "$ROOT/install.sh"
while IFS= read -r -d "" f; do bash -n "$f"; done < <(find "$ROOT/scripts" "$ROOT/config" -type f -name '*.sh' -print0)
bash "$ROOT/tests/config-selection.sh"
python3 - "$ROOT" <<'PY'
import json,pathlib,sys
root=pathlib.Path(sys.argv[1])
files=list((root/"config").rglob("*.json"))+[root/"config/waybar/config"]
for f in files:
    json.loads(f.read_text(encoding="utf-8"))
wofi=(root/"config/wofi/config").read_text(encoding="utf-8")
assert "allow_images=true" in wofi, "Wofi image support is disabled"
dock=json.loads((root/"config/waybar/dock.json").read_text(encoding="utf-8"))
assert dock.get("layer") == "overlay", "Dock must use overlay layer"
assert dock.get("exclusive") is True, "Dock must reserve its screen area"
assert dock["wlr/taskbar"].get("on-click-right") == "minimize-raise", "Taskbar right-click must use a supported Waybar action"
assert "custom/window-menu" in dock["modules-center"], "Dedicated window menu button is missing"
assert dock["custom/window-menu"].get("on-click") == "~/.local/bin/hypr-simple-window-menu", "Window menu action is not wired"
calendar=(root/"scripts/show-calendar.sh").read_text(encoding="utf-8")
assert "zenity --calendar" in calendar, "Interactive calendar is missing"
window_menu=(root/"scripts/dock-window-menu.sh").read_text(encoding="utf-8")
assert "closewindow" in window_menu and "address:$target" in window_menu, "Window menu must target the selected window"
wallpapers=list((root/"assets/wallpapers").glob("*.svg"))
assert len(wallpapers) >= 3, "Expected at least three extra wallpapers"
for wallpaper in wallpapers:
    svg=wallpaper.read_text(encoding="utf-8")
    assert 'viewBox="0 0 1600 900"' in svg, f"Unexpected wallpaper size: {wallpaper.name}"
print(f"JSON validation passed: {len(files)} file(s)")
print(f"Wallpaper validation passed: {len(wallpapers)} file(s), 1600x900")
print("Dock and calendar integration checks passed")
PY
luac -p "$ROOT/config/hypr/hyprland.lua"
"$ROOT/install.sh" --help >/dev/null
echo "Smoke tests passed."
