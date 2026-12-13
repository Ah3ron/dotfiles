#!/bin/bash
# Install packages required by these dotfiles (Arch Linux / CachyOS).
# Runs once via chezmoi (run_once). Safe to re-run manually.
set -euo pipefail

# --- gum-styled output (plain fallback if gum is missing) ---
if command -v gum >/dev/null 2>&1; then
	ui_header() { gum style --border rounded --border-foreground 208 --padding "0 1" --foreground 208 "$*"; }
	ui_ok() { gum style --foreground 76 "✔ $*"; }
	ui_warn() { gum style --foreground 214 "✖ $*"; }
	ui_confirm() { gum confirm "$*"; }
else
	ui_header() { echo "=== $* ==="; }
	ui_ok() { echo "✔ $*"; }
	ui_warn() { echo "✖ $*"; }
	ui_confirm() { read -rp "$* [y/N] " answer; [[ "$answer" =~ ^[Yy]$ ]]; }
fi

REPO_PKGS=(
	# Hyprland + Noctalia desktop
	hyprland
	xdg-desktop-portal-hyprland
	hyprpicker
	matugen
	noctalia
	mpvpaper
	brightnessctl
	grim
	slurp
	wl-clipboard
	# terminals & shell prompt
	ghostty
	alacritty
	starship
	gum
	# CLI tools
	neovim
	ripgrep
	yazi
	zoxide
	btop
	cava
	fastfetch
	mpv
	# audio
	pipewire-alsa
	pipewire-pulse
	wireplumber
	gst-plugin-pipewire
	pavucontrol
	# fonts (ghostty uses FiraCode Nerd Font)
	ttf-firacode-nerd
	noto-fonts
	noto-fonts-cjk
	noto-fonts-emoji
	# AUR helper
	yay
)

ui_header "Arch packages for dotfiles (${#REPO_PKGS[@]} total)"

# Ask before touching the system — declining exits cleanly (e.g. during chezmoi apply)
if ! ui_confirm "Install missing packages with pacman?"; then
	ui_warn "Skipped by user"
	exit 0
fi

missing=()
for pkg in "${REPO_PKGS[@]}"; do
	pacman -Qq "$pkg" &>/dev/null || missing+=("$pkg")
done

if ((${#missing[@]} == 0)); then
	ui_ok "Everything is already installed"
	exit 0
fi

ui_header "Installing: ${missing[*]}"
sudo pacman -S --needed --noconfirm "${missing[@]}"
ui_ok "Done"
