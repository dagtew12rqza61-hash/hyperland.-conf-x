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
printf '%s\n' "${MOCK_MONITORS_JSON:-[]}"
MOCK
cat > "$TMP/bin/pgrep" <<'MOCK'
#!/usr/bin/env bash
[[ "$*" == *"-u "* && "$*" == *"-x hyprpaper"* ]] || exit 8
exit 1
MOCK
cat > "$TMP/bin/pkill" <<'MOCK'
#!/usr/bin/env bash
[[ "$*" == *"-u "* && "$*" == *"-x hyprpaper"* ]] || exit 8
exit 0
MOCK
cat > "$TMP/bin/hyprpaper" <<'MOCK'
#!/usr/bin/env bash
[[ "$1" == "--config" && -s "$2" ]] || exit 9
cp -- "$2" "$CAPTURE_CONFIG"
MOCK
chmod +x "$TMP/bin/"*
run_selector() {
    CAPTURE_CONFIG="$TMP/captured.conf" \
    MOCK_MONITORS_JSON="$1" \
    HOME="$TMP/home" \
    XDG_RUNTIME_DIR="$TMP/runtime" \
    HYPRLAND_INSTANCE_SIGNATURE="test-instance" \
    PATH="$TMP/bin:$PATH" \
    bash "$ROOT/scripts/select-wallpaper.sh"
}
run_selector '[{"name":"DP-1","width":1600,"height":900},{"name":"HDMI-A-1","width":1920,"height":1080}]'
grep -Fq "$TMP/home/.local/share/backgrounds/mazda-3-tcr-1600x900.webp" "$TMP/captured.conf"
grep -Fq "$TMP/home/.local/share/backgrounds/hypr-simple.png" "$TMP/captured.conf"
[[ "$(grep -c '^wallpaper {' "$TMP/captured.conf")" -eq 2 ]]
printf 'stable-config' > "$TMP/expected.conf"
cp "$TMP/captured.conf" "$TMP/expected.conf"
if run_selector 'not-json' >/dev/null 2>&1; then
    echo "Malformed monitor JSON unexpectedly succeeded." >&2
    exit 1
fi
cmp -s "$TMP/expected.conf" "$TMP/captured.conf"
if run_selector '[{"name":"DP-1","width":1600,"height":900},{"name":"DP-1","width":1920,"height":1080}]' >/dev/null 2>&1; then
    echo "Duplicate monitor names unexpectedly succeeded." >&2
    exit 1
fi
cmp -s "$TMP/expected.conf" "$TMP/captured.conf"
rm -f "$TMP/home/.local/share/backgrounds/mazda-3-tcr-1600x900.webp"
run_selector '[{"name":"DP-1","width":1600,"height":900}]'
grep -Fq "$TMP/home/.local/share/backgrounds/hypr-simple.png" "$TMP/captured.conf"
if grep -Fq 'mazda-3-tcr-1600x900.webp' "$TMP/captured.conf"; then
    echo "Missing Mazda wallpaper was selected." >&2
    exit 1
fi
rm -f "$TMP/home/.local/share/backgrounds/hypr-simple.png"
if run_selector '[{"name":"DP-1","width":1600,"height":900}]' >/dev/null 2>&1; then
    echo "Missing fallback wallpaper unexpectedly succeeded." >&2
    exit 1
fi
echo "Wallpaper selector hardening tests passed."
