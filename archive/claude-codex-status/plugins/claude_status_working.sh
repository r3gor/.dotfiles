#!/usr/bin/env bash

SKETCHYBAR_BIN="${SKETCHYBAR_BIN:-/opt/homebrew/bin/sketchybar}"
STATE_FILE="${TMPDIR:-/tmp}/claude-sketchybar.state"

printf 'working' > "$STATE_FILE"

if [ ! -x "$SKETCHYBAR_BIN" ]; then
  exit 0
fi

CONFIG_DIR="${CONFIG_DIR:-$HOME/.config/sketchybar}"
source "$CONFIG_DIR/colors.sh"

"$SKETCHYBAR_BIN" --set claude_gap drawing=on \
  --set claude_icon drawing=on \
  --set claude_alert drawing=on label="·" label.color="$STATUS_INFO" updates=on \
  >/dev/null 2>&1 || true
