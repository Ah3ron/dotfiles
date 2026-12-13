#!/usr/bin/env bash
set -euo pipefail
# Args: $1=image_file (optional)
# Without arg: uploads the newest screenshot from $HOME/Pictures (recursively).
# Uploads the image and opens it in Google Lens.
# The source file belongs to the shell's screenshot dir and is never deleted.
# Exit 1 — missing dependency (dep name written to stdout)
# Exit 2 — file not found
# Exit 3 — upload failed
# All errors are also reported via a desktop notification.

notify_err() { # $1=summary, $2=body
  command -v notify-send >/dev/null 2>&1 &&
    notify-send -a "Google Lens" "$1" "$2"
}

die() { # $1=exit code, $2=summary, $3=body
  notify_err "$2" "$3"
  exit "$1"
}

for dep in curl jq xdg-open; do
  command -v "$dep" >/dev/null 2>&1 || {
    echo "$dep"
    die 1 "Нет зависимости" "Установите: $dep"
  }
done

FILE="${1:-}"
if [ -n "$FILE" ]; then
  [ -f "$FILE" ] || die 2 "Файл не найден" "$FILE"
else
  FILE=$(find "$HOME/Pictures" -type f \( -name 'screenshot_*.png' -o -name 'screenshot_*.jpg' \) -printf '%T@ %p\n' 2>/dev/null |
    sort -rn | sed -n '1s/^[0-9.]* //p' || true)
  [ -n "$FILE" ] && [ -f "$FILE" ] ||
    die 2 "Скриншот не найден" "Нет screenshot_*.png/jpg в ~/Pictures"
fi

RESP=$(curl -sS -f -A 'Mozilla/5.0' --connect-timeout 15 --max-time 60 \
  -F "file=@$FILE" 'https://tmpfiles.org/api/v1/upload' 2>&1) ||
  die 3 "Ошибка загрузки" "$RESP"

PAGE_URL=$(printf '%s' "$RESP" | jq -r '.data.url // empty' 2>/dev/null || true)
[ -n "$PAGE_URL" ] || die 3 "Ошибка загрузки" "Неожиданный ответ: ${RESP:0:200}"

# Viewer page -> direct download link (tokened /dl/ URL, only place it exists)
PAGE=$(curl -sS -f -L -A 'Mozilla/5.0' --connect-timeout 15 --max-time 30 "$PAGE_URL" 2>&1) ||
  die 3 "Ошибка загрузки" "Страница недоступна: $PAGE_URL"
URL=$(printf '%s' "$PAGE" | grep -oE 'https://tmpfiles\.org/dl/[0-9]+\.[a-f0-9]+/[^"]+' | head -1)
[ -n "$URL" ] || die 3 "Ошибка загрузки" "Не найдена прямая ссылка: ${PAGE:0:200}"

(
  if ! xdg-open "https://lens.google.com/uploadbyurl?url=$URL" >/dev/null 2>&1; then
    notify_err "Ошибка" "Не удалось открыть браузер"
  fi
) &
