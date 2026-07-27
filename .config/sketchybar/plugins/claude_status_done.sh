#!/usr/bin/env bash

SKETCHYBAR_BIN="${SKETCHYBAR_BIN:-/opt/homebrew/bin/sketchybar}"
STATE_FILE="${TMPDIR:-/tmp}/claude-sketchybar.state"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

if [ -f "$STATE_FILE" ] && [ "$(cat "$STATE_FILE")" = "attention" ]; then
  exit 1
fi

STATE_TOKEN="success:$$:$(date +%s)"
printf '%s' "$STATE_TOKEN" > "$STATE_FILE"

CONFIG_DIR="${CONFIG_DIR:-$HOME/.config/sketchybar}"

if [ -x "$SKETCHYBAR_BIN" ]; then
  source "$CONFIG_DIR/colors.sh"

  "$SKETCHYBAR_BIN" --set claude_gap drawing=on \
    --set claude_icon drawing=on \
    --set claude_alert drawing=on label="✓" label.color="$OK" updates=off \
    >/dev/null 2>&1 || true
fi

/usr/bin/nohup "$SCRIPT_DIR/claude_status_autoclear.sh" "$STATE_TOKEN" \
  >/dev/null 2>&1 &
