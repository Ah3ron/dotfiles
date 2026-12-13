#!/usr/bin/env bash
# Apply Hyprland cursor theme + env for freshly spawned clients.
# Usage: cursor-set.sh <theme-name> [size]
set -euo pipefail

theme="${1:?usage: cursor-set.sh <theme> [size]}"
size="${2:-24}"

hyprctl setcursor "$theme" "$size" >/dev/null 2>&1 || true
hyprctl eval "hl.env(\"HYPRCURSOR_THEME\", \"$theme\")" >/dev/null 2>&1 || true
hyprctl eval "hl.env(\"XCURSOR_THEME\", \"$theme\")" >/dev/null 2>&1 || true
hyprctl eval "hl.env(\"HYPRCURSOR_SIZE\", \"$size\")" >/dev/null 2>&1 || true
hyprctl eval "hl.env(\"XCURSOR_SIZE\", \"$size\")" >/dev/null 2>&1 || true
