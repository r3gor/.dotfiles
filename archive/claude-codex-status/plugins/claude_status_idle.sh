#!/usr/bin/env bash

SKETCHYBAR_BIN="${SKETCHYBAR_BIN:-/opt/homebrew/bin/sketchybar}"
STATE_FILE="${TMPDIR:-/tmp}/claude-sketchybar.state"

if [ -f "$STATE_FILE" ] && [ "$(cat "$STATE_FILE")" = "attention" ]; then
  exit 0
fi

rm -f "$STATE_FILE"

if [ ! -x "$SKETCHYBAR_BIN" ]; then
  exit 0
fi

"$SKETCHYBAR_BIN" --set claude_gap drawing=off \
  --set claude_icon drawing=off \
  --set claude_alert drawing=off updates=off \
  >/dev/null 2>&1 || true
