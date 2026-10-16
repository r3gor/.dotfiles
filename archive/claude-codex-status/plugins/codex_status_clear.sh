#!/usr/bin/env bash

SKETCHYBAR_BIN="${SKETCHYBAR_BIN:-/opt/homebrew/bin/sketchybar}"
STATE_FILE="${TMPDIR:-/tmp}/codex-sketchybar.state"

rm -f "$STATE_FILE"

if [ ! -x "$SKETCHYBAR_BIN" ]; then
  exit 0
fi

"$SKETCHYBAR_BIN" --set codex_gap drawing=off \
  --set codex_icon drawing=off \
  --set codex_alert drawing=off updates=off \
  >/dev/null 2>&1 || true
