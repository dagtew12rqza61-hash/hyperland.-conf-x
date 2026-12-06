#!/usr/bin/env bash
set -Eeuo pipefail
ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
selector="$ROOT/scripts/select-hypr-config.sh"
[[ "$("$selector" 0.54.3)" == "hyprland.conf" ]]
[[ "$("$selector" 0.55.0)" == "hyprland.lua" ]]
[[ "$("$selector" 0.57.2)" == "hyprland.lua" ]]
[[ "$("$selector" 1.0.0)" == "hyprland.lua" ]]
if "$selector" invalid >/dev/null 2>&1; then
  echo "Invalid version was accepted" >&2
  exit 1
fi
echo "Hyprland config selection tests passed."
