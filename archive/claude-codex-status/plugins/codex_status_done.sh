#!/usr/bin/env bash

SKETCHYBAR_BIN="${SKETCHYBAR_BIN:-/opt/homebrew/bin/sketchybar}"
STATE_FILE="${TMPDIR:-/tmp}/codex-sketchybar.state"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"


STATE_TOKEN="success:$$:$(date +%s)"
printf '%s' "$STATE_TOKEN" > "$STATE_FILE"

CONFIG_DIR="${CONFIG_DIR:-$HOME/.config/sketchybar}"

if [ -x "$SKETCHYBAR_BIN" ]; then
  source "$CONFIG_DIR/colors.sh"

  "$SKETCHYBAR_BIN" --set codex_gap drawing=on \
    --set codex_icon drawing=on \
    --set codex_alert drawing=on label="✓" label.color="$OK" updates=off \
    >/dev/null 2>&1 || true
fi

/usr/bin/nohup "$SCRIPT_DIR/codex_status_autoclear.sh" "$STATE_TOKEN" \
  >/dev/null 2>&1 &
