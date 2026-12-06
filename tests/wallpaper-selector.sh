#!/usr/bin/env bash
set -Eeuo pipefail
ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
TMP="$(mktemp -d)"
trap 'rm -rf -- "$TMP"' EXIT
mkdir -p "$TMP/bin" "$TMP/home/.local/share/backgrounds" "$TMP/runtime"
printf 'fallback-test' > "$TMP/home/.local/share/backgrounds/hypr-simple.png"
printf 'mazda-test' > "$TMP/home/.local/share/backgrounds/mazda-3-tcr-1600x900.webp"
cat > "$TMP/bin/hyprctl" <<'MOCK'
#!/usr/bin/env bash
printf '%s\n' '[{"name":"DP-1","width":1600,"height":900},{"name":"HDMI-A-1","width":1920,"height":1080}]'
MOCK
cat > "$TMP/bin/pgrep" <<'MOCK'
#!/usr/bin/env bash
exit 1
MOCK
cat > "$TMP/bin/pkill" <<'MOCK'
#!/usr/bin/env bash
exit 0
MOCK
cat > "$TMP/bin/hyprpaper" <<'MOCK'
#!/usr/bin/env bash
[[ "$1" == "--config" && -s "$2" ]] || exit 9
cp -- "$2" "$CAPTURE_CONFIG"
MOCK
chmod +x "$TMP/bin/"*
CAPTURE_CONFIG="$TMP/captured.conf" \
HOME="$TMP/home" \
XDG_RUNTIME_DIR="$TMP/runtime" \
HYPRLAND_INSTANCE_SIGNATURE="test-instance" \
PATH="$TMP/bin:$PATH" \
bash "$ROOT/scripts/select-wallpaper.sh"
grep -Fq "$TMP/home/.local/share/backgrounds/mazda-3-tcr-1600x900.webp" "$TMP/captured.conf"
grep -Fq "$TMP/home/.local/share/backgrounds/hypr-simple.png" "$TMP/captured.conf"
[[ "$(grep -c '^wallpaper {' "$TMP/captured.conf")" -eq 2 ]]
echo "Wallpaper resolution-selection test passed."
