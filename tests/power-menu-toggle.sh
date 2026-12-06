#!/usr/bin/env bash
set -Eeuo pipefail
ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
tmp="$(mktemp -d)"
cleanup() {
  if [[ -n "${first_pid:-}" ]]; then kill "$first_pid" 2>/dev/null || true; fi
  rm -rf "$tmp"
}
trap cleanup EXIT
mkdir -p "$tmp/bin" "$tmp/runtime"
python_bin="$(command -v python3)"
cat > "$tmp/bin/wofi" <<EOF
#!$python_bin
import time
time.sleep(30)
EOF
chmod 0755 "$tmp/bin/wofi"
export PATH="$tmp/bin:$PATH"
export XDG_RUNTIME_DIR="$tmp/runtime"
bash "$ROOT/config/hypr/power-menu.sh" &
first_pid=$!
pid_file="$XDG_RUNTIME_DIR/hypr-simple/power-menu.pid"
for _ in {1..200}; do
  [[ -s "$pid_file" ]] && break
  kill -0 "$first_pid" 2>/dev/null || break
  sleep 0.01
done
[[ -s "$pid_file" ]] || { echo "Power menu did not publish its process identity" >&2; exit 1; }
read -r wofi_pid wofi_start < "$pid_file"
[[ "$wofi_pid" =~ ^[0-9]+$ && "$wofi_start" =~ ^[0-9]+$ ]] || { echo "Invalid power menu process identity" >&2; exit 1; }
bash "$ROOT/config/hypr/power-menu.sh"
wait "$first_pid"
[[ ! -e "$pid_file" ]] || { echo "Power menu left a stale PID file" >&2; exit 1; }
echo "Power menu double-click lifecycle test passed."
