#!/usr/bin/env bash
set -euo pipefail
version="${1:-}"
if [[ ! "$version" =~ ^([0-9]+)\.([0-9]+)(\.[0-9]+)? ]]; then
  echo "Invalid Hyprland version: $version" >&2
  exit 2
fi
major="${BASH_REMATCH[1]}"
minor="${BASH_REMATCH[2]}"
if (( major > 0 || minor >= 55 )); then
  printf '%s\n' "hyprland.lua"
else
  printf '%s\n' "hyprland.conf"
fi
