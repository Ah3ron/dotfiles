# dotfiles

Personal dotfiles for **CachyOS (Arch Linux)** with **Hyprland** and the **Noctalia** shell, managed with [chezmoi](https://www.chezmoi.io/).

## What's inside

- **Hyprland** — window manager config + helper scripts (cursor theme setup, Google Lens screenshot lookup)
- **Noctalia** — shell/theme config, matugen templates (hypr cursor theme, Telegram theme generation)
- **ghostty** — terminal config + noctalia theme
- **neovim**, **starship**, **mpv** (with [Anime4K](https://github.com/bloc97/Anime4K) shaders), **matugen**, and more
- **Wallpapers** in `Pictures/Wallpapers`

## Setup (new machine)

1. Install chezmoi and git:

   ```sh
   sudo pacman -S --needed chezmoi git
   ```

2. Bootstrap everything:

   ```sh
   chezmoi init --apply Ah3ron
   ```

   On first apply, `run_once_install-arch-packages.sh` offers to install all required packages, and `run_once_install-anime4k.sh` downloads the Anime4K shaders into `~/.config/mpv/shaders`.

3. Add your secrets to `~/.config/chezmoi/chezmoi.toml` and re-apply:

   ```toml
   [data]
   teyvatmeToken = "..."
   wallhavenKey = "..."
   ```

   ```sh
   chezmoi apply
   ```

## Secrets

Secrets are never committed. `dot_config/noctalia/settings.toml` is a chezmoi template that pulls values from the local `~/.config/chezmoi/chezmoi.toml` config file (see step 3 above).

## Scripts

- `run_once_install-arch-packages.sh` — checks which required packages are missing and installs them with `pacman` (asks for confirmation first)
- `run_once_install-anime4k.sh` — downloads [Anime4K](https://github.com/bloc97/Anime4K) v4.0.1 shaders into `~/.config/mpv/shaders` (skips if already installed, fails soft)

## Day-to-day

```sh
chezmoi edit          # edit managed files
chezmoi diff          # preview changes
chezmoi apply -v      # apply changes
chezmoi cd            # jump to the source repo
```
