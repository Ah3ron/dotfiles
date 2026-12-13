#!/usr/bin/env python3
"""Build a real Telegram Desktop theme archive from the rendered palette.

Noctalia's template engine writes a plain-text palette, but Telegram Desktop
only changes the chat wallpaper when the .tdesktop-theme file is a ZIP archive
bundling a background image. This script packs colors.tdesktop-theme plus a
background image into the final theme file so the chat background follows
theme/wallpaper changes.

Background = the current Noctalia wallpaper (blurred + dimmed for readability).
If the wallpaper is unavailable it falls back to a solid colors.background fill.

Runs as the user template post_hook after each palette change.
Usage: build-telegram-theme.py [mode]   (mode: dark|light, default dark)
"""

import io
import os
import re
import subprocess
import sys
import tempfile
import zipfile
from pathlib import Path


def xdg_config_home() -> Path:
    v = os.environ.get("XDG_CONFIG_HOME")
    return Path(v) if v else Path.home() / ".config"


STAGING = xdg_config_home() / "noctalia" / "templates" / ".telegram-colors.staging"
OUT = xdg_config_home() / "telegram-desktop" / "themes" / "noctalia.tdesktop-theme"
THUMBNAIL = (1600, 1600)  # scale cap before blurring
DIM = {"dark": 0.5, "light": 0.62}
SOLID_SIZE = (1920, 1080)  # solid fallback
FALLBACK_BG = "#131313"


def current_wallpaper() -> Path | None:
    """Wallpaper the shell is actually using (same source as the palette)."""
    try:
        r = subprocess.run(
            ["noctalia", "msg", "wallpaper-get"],
            capture_output=True,
            text=True,
            timeout=5,
        )
        if r.returncode == 0:
            for line in reversed(r.stdout.strip().splitlines()):
                p = Path(line.strip().strip('"')).expanduser()
                if p.is_file():
                    return p
    except Exception:
        pass
    # Fallback: settings.toml (default first, then monitors, then last).
    settings = xdg_config_home() / "noctalia" / "settings.toml"
    if settings.is_file():
        candidates = []
        section = ""
        for line in settings.read_text(encoding="utf-8").splitlines():
            m = re.match(r"\s*\[([^\]]+)\]", line)
            if m:
                section = m.group(1)
                continue
            m = re.match(r'\s*path\s*=\s*"([^"]+)"', line)
            if m and section.startswith("wallpaper"):
                prio = (
                    0
                    if section == "wallpaper.default"
                    else 1
                    if "monitor" in section
                    else 2
                )
                candidates.append((prio, Path(m.group(1)).expanduser()))
        for _, p in sorted(candidates):
            if p.is_file():
                return p
    return None


def wallpaper_background(mode: str):
    """Blurred + dimmed wallpaper as (zip entry name, bytes), or None."""
    try:
        from PIL import Image, ImageEnhance, ImageFilter, ImageOps

        src = current_wallpaper()
        if src is None:
            return None
        try:
            resample = Image.Resampling.LANCZOS
        except AttributeError:  # older Pillow
            resample = Image.LANCZOS
        img = ImageOps.exif_transpose(Image.open(src)).convert("RGB")
        img.thumbnail(THUMBNAIL, resample)
        radius = max(10, img.size[0] // 56)
        img = img.filter(ImageFilter.GaussianBlur(radius))
        img = ImageEnhance.Brightness(img).enhance(DIM.get(mode, DIM["dark"]))
        buf = io.BytesIO()
        img.save(buf, format="JPEG", quality=82, optimize=True)
        return ("background.jpg", buf.getvalue())
    except Exception as exc:
        print(
            f"warning: wallpaper background failed ({exc}); using solid color",
            file=sys.stderr,
        )
        return None


def solid_background(palette: str):
    """Solid windowBg (colors.background) fill as (zip entry name, bytes)."""
    from PIL import Image

    m = re.search(r"^\s*windowBg:\s*(#[0-9a-fA-F]{6})", palette, re.MULTILINE)
    color = m.group(1) if m else FALLBACK_BG
    rgb = tuple(int(color[i : i + 2], 16) for i in (1, 3, 5))
    img = Image.new("RGB", SOLID_SIZE, rgb)
    buf = io.BytesIO()
    img.save(buf, format="PNG", optimize=True)
    return ("background.png", buf.getvalue())


def main() -> int:
    if not STAGING.is_file():
        print(f"error: staging palette not found: {STAGING}", file=sys.stderr)
        return 1

    palette = STAGING.read_text(encoding="utf-8")

    mode = (sys.argv[1] if len(sys.argv) > 1 else "dark").strip().lower()
    if mode not in DIM:
        mode = "dark"

    background = wallpaper_background(mode) or solid_background(palette)

    OUT.parent.mkdir(parents=True, exist_ok=True)
    fd, tmp = tempfile.mkstemp(dir=OUT.parent, prefix=".noctalia-telegram-", suffix=".tmp")
    os.close(fd)
    try:
        with zipfile.ZipFile(tmp, "w", zipfile.ZIP_DEFLATED) as z:
            z.writestr("colors.tdesktop-theme", palette)
            z.writestr(background[0], background[1])
        os.replace(tmp, OUT)
    except BaseException:
        try:
            os.unlink(tmp)
        except OSError:
            pass
        raise

    return 0


if __name__ == "__main__":
    sys.exit(main())
