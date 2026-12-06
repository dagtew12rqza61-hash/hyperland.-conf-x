#!/usr/bin/env bash
set -Eeuo pipefail
ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
bash -n "$ROOT/install.sh"
bash -n "$ROOT/scripts/set-language.sh"
bash -n "$ROOT/scripts/doctor.sh"
bash -n "$ROOT/scripts/select-hypr-config.sh"
bash "$ROOT/tests/config-selection.sh"
command -v luac >/dev/null 2>&1 && luac -p "$ROOT/config/hypr/hyprland.lua"
while IFS= read -r -d "" f; do bash -n "$f"; done < <(find "$ROOT/config" -type f -name '*.sh' -print0)
python3 - "$ROOT" <<'PY'
import json,pathlib,sys
root=pathlib.Path(sys.argv[1])
files=list((root/"config").rglob("*.json"))+[root/"config/waybar/config"]
for f in files:
    json.loads(f.read_text(encoding="utf-8"))
print(f"JSON validation passed: {len(files)} file(s)")
PY
"$ROOT/install.sh" --help >/dev/null
echo "Smoke tests passed."
