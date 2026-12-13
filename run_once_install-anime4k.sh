#!/bin/bash
# Install Anime4K shaders for mpv (https://github.com/bloc97/Anime4K)
# Runs once via chezmoi (run_once). Safe to re-run manually.
set -euo pipefail

version="4.0.1"
asset="Anime4K_v4.0.zip" # release v4.0.1 ships the v4.0 zip
url="https://github.com/bloc97/Anime4K/releases/download/v${version}/${asset}"
dest="$HOME/.config/mpv/shaders"
stamp="$dest/.anime4k-version"

# --- gum-styled output (plain fallback if gum is missing) ---
if command -v gum >/dev/null 2>&1; then
	ui_header() { gum style --border rounded --border-foreground 212 --padding "0 1" --foreground 212 "$*"; }
	ui_ok() { gum style --foreground 76 "✔ $*"; }
	ui_warn() { gum style --foreground 214 "✖ $*"; }
else
	ui_header() { echo "=== $* ==="; }
	ui_ok() { echo "✔ $*"; }
	ui_warn() { echo "✖ $*"; }
fi

ui_header "Installing Anime4K v${version} → ${dest}"

# Skip if this exact version is already installed
if [[ -f "$stamp" && "$(cat "$stamp")" == "$version" ]]; then
	ui_ok "Already installed"
	exit 0
fi

tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT

if ! curl -fsSL "$url" -o "$tmp/Anime4K.zip"; then
	ui_warn "Download failed (offline?) — skipping"
	exit 0
fi

mkdir -p "$tmp/x" "$dest"
if command -v unzip >/dev/null 2>&1; then
	unzip -q "$tmp/Anime4K.zip" -d "$tmp/x"
else
	bsdtar -xf "$tmp/Anime4K.zip" -C "$tmp/x"
fi

count=$(find "$tmp/x" -type f -name '*.glsl' | wc -l)
if ((count == 0)); then
	ui_warn "No .glsl shaders found in archive"
	exit 1
fi

find "$tmp/x" -type f -name '*.glsl' -exec cp -f {} "$dest/" \;
echo "$version" > "$stamp"
ui_ok "Installed ${count} shaders"
