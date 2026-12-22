#!/bin/zsh
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
cd "$ROOT"

if ! command -v create-dmg >/dev/null 2>&1; then
  echo "Не найден create-dmg. Установите его командой: brew install create-dmg" >&2
  exit 1
fi

"$SCRIPT_DIR/build-app.sh"

VERSION="$(/usr/libexec/PlistBuddy -c 'Print :CFBundleShortVersionString' Support/Info.plist)"
APP="$ROOT/dist/TeamLeadDesk.app"
DMG="$ROOT/dist/TeamLeadDesk-$VERSION.dmg"
DMG_NAME="$(basename "$DMG")"
STAGING="$(mktemp -d "${TMPDIR:-/tmp}/teamlead-dmg.XXXXXX")"
cleanup() {
  rm -rf "$STAGING"
  find "$ROOT/dist" -maxdepth 1 -name "rw.*.$DMG_NAME" -delete 2>/dev/null || true
}
trap cleanup EXIT

ditto "$APP" "$STAGING/TeamLeadDesk.app"

echo "Сборка установщика..."
attempt=1
while true; do
  if create-dmg \
    --volname "Тимлид" \
    --volicon "$ROOT/Support/AppIcon.icns" \
    --background "$ROOT/Support/InstallerBackground.png" \
    --window-pos 200 140 \
    --window-size 660 390 \
    --text-size 13 \
    --icon-size 128 \
    --icon "TeamLeadDesk.app" 165 188 \
    --hide-extension "TeamLeadDesk.app" \
    --app-drop-link 495 188 \
    --app-drop-link-name "Программы" \
    --no-internet-enable \
    --overwrite \
    "$DMG" "$STAGING"; then
    break
  fi
  if [[ "$attempt" -ge 3 ]]; then
    echo "Не удалось собрать DMG после трёх попыток." >&2
    exit 1
  fi
  attempt=$((attempt + 1))
  echo "Повторная попытка сборки DMG ($attempt из 3)..." >&2
  sleep 2
done

echo "Готово: $DMG"
