#!/usr/bin/env bash
set -Eeuo pipefail
ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
bash -n "$ROOT/install.sh"
while IFS= read -r -d "" f; do bash -n "$f"; done < <(find "$ROOT/scripts" "$ROOT/config" -type f -name '*.sh' -print0)
bash "$ROOT/tests/config-selection.sh"
bash "$ROOT/tests/power-menu-toggle.sh"
bash "$ROOT/tests/wallpaper-selector.sh"
python3 - "$ROOT" <<'PY'
import json,pathlib,sys
root=pathlib.Path(sys.argv[1])
files=list((root/"config").rglob("*.json"))+[root/"config/waybar/config"]
for f in files:
    json.loads(f.read_text(encoding="utf-8"))
wofi=(root/"config/wofi/config").read_text(encoding="utf-8")
assert "allow_images=true" in wofi, "Wofi image support is disabled"
dock=json.loads((root/"config/waybar/dock.json").read_text(encoding="utf-8"))
assert dock.get("layer") == "top", "Dock must stay above windows on the top layer"
assert dock.get("exclusive") is True, "Dock must reserve its screen area"
assert "bash -c" in dock["custom/window-menu"].get("on-click",""), "Window menu must use a shell launcher"
assert dock["wlr/taskbar"].get("on-click-right") == "minimize-raise", "Taskbar right-click must use a supported Waybar action"
assert "custom/window-menu" in dock["modules-center"], "Dedicated window menu button is missing"
assert "hypr-simple-window-menu" in dock["custom/window-menu"].get("on-click","") and "bash" in dock["custom/window-menu"].get("on-click",""), "Window menu must use a shell-expanded launcher"
top=json.loads((root/"config/waybar/config").read_text(encoding="utf-8"))
assert "hypr-simple-calendar" in top["clock"].get("on-click",""), "Clock must launch the calendar helper"
calendar=(root/"scripts/show-calendar.sh").read_text(encoding="utf-8")
assert "zenity --calendar" in calendar, "Interactive calendar is missing"
assert 'GTK_THEME="Adwaita:dark"' in calendar, "Calendar must force a dark GTK theme"
assert 'LANGUAGE="ru:ru_RU"' in calendar, "Calendar must request Russian translations"
assert "LC_TIME" in calendar, "Calendar must set the date locale"
assert "localedef --no-archive" in calendar, "Calendar must generate a user-local Russian locale when needed"
window_menu=(root/"scripts/dock-window-menu.sh").read_text(encoding="utf-8")
assert "hl.dsp.window.close" in window_menu and "address:$target" in window_menu, "Window menu must target the selected window"
lua=(root/"config/hypr/hyprland.lua").read_text(encoding="utf-8")
assert '+ M"' in lua and "hypr-simple-window-menu" in lua, "Window menu keyboard shortcut is missing"
assert '+ SHIFT + C"' in lua and "hypr-simple-calendar" in lua, "Calendar keyboard shortcut is missing"
assert "hl.dsp.window.float" in window_menu and "action = 'on'" in window_menu, "Pin action must convert tiled windows to floating safely"
assert "flock -n 9" in window_menu, "Window menu must prevent duplicate instances"
app_menu=(root/"scripts/toggle-app-menu.sh").read_text(encoding="utf-8")
power_menu=(root/"config/hypr/power-menu.sh").read_text(encoding="utf-8")
assert "hypr-simple-app-menu" in dock["custom/launcher"].get("on-click",""), "Launcher must use the toggle helper"
assert "--key-cancel Escape" in app_menu, "Application menu must close on Escape"
assert "--key-cancel Escape" in power_menu, "Power menu must close on Escape"
assert "--key-cancel Escape" in window_menu, "Window menu must close on Escape"
assert "power-menu.sh" in dock["custom/power"].get("on-click",""), "Power button must use the toggle script"
for menu_name, menu in (("app",app_menu),("power",power_menu)):
    assert "flock -x 9" in menu and "kill -TERM" in menu and "pid_file" in menu, f"{menu_name} menu must be single-instance and toggle on repeated click"
assert "proc_start_time" in power_menu and "fields[19]" in power_menu, "Power menu must validate PID reuse using /proc start time"
wallpaper_selector=(root/"scripts/select-wallpaper.sh").read_text(encoding="utf-8")
assert "1600, 900" in wallpaper_selector and "mazda-3-tcr-1600x900.webp" in wallpaper_selector, "1600x900 monitor must select the Mazda wallpaper"
assert "flock -n 9" in wallpaper_selector and "HYPRLAND_INSTANCE_SIGNATURE" in wallpaper_selector, "Wallpaper selector must be session-scoped and single-instance"
assert "pgrep -u \"$UID_NUM\" -x hyprpaper" in wallpaper_selector and "pkill -u \"$UID_NUM\" -x hyprpaper" in wallpaper_selector, "Wallpaper selector must only manage current-user hyprpaper processes"
assert "os.fsync(directory_fd)" in wallpaper_selector, "Wallpaper config replacement must sync its parent directory"
assert "runtime directory is not owned" in wallpaper_selector and "chmod 700" in wallpaper_selector, "Wallpaper runtime directory must be private and user-owned"
assert "os.replace(temporary, target)" in wallpaper_selector and "fsync" in wallpaper_selector, "Wallpaper config must be written atomically"
assert "hypr-simple.png" in wallpaper_selector and "hyprpaper --config" in wallpaper_selector, "Other resolutions must use fallback wallpaper"
assert "hypr-simple-wallpaper" in lua, "Hyprland must start the resolution-aware wallpaper selector"
assert "select-wallpaper.sh" in (root/"install.sh").read_text(encoding="utf-8"), "Wallpaper selector must be installed"
assert "( exec wofi " in power_menu and "kill -KILL" in power_menu, "Power menu must track the actual Wofi process and force-close if TERM is ignored"
assert "hypr-simple-app-menu" in (root/"install.sh").read_text(encoding="utf-8"), "Application menu helper must be installed and backed up"
assert "hl.dsp.window.move" in window_menu and "hl.dsp.window.fullscreen" in window_menu, "Window actions must use the Lua dispatcher API"
assert "^0x[[:xdigit:]]+$" in window_menu, "Window menu must validate the target address"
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
