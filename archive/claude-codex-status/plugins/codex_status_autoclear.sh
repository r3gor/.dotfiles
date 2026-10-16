#!/usr/bin/env bash

EXPECTED_STATE="${1:-}"
STATE_FILE="${TMPDIR:-/tmp}/codex-sketchybar.state"
SKETCHYBAR_BIN="${SKETCHYBAR_BIN:-/opt/homebrew/bin/sketchybar}"

sleep "${CODEX_SUCCESS_DURATION:-10}"

if [ -z "$EXPECTED_STATE" ] || [ ! -f "$STATE_FILE" ]; then
  exit 0
fi

if [ "$(cat "$STATE_FILE")" != "$EXPECTED_STATE" ]; then
  exit 0
fi

rm -f "$STATE_FILE"

if [ ! -x "$SKETCHYBAR_BIN" ]; then
  exit 0
fi

"$SKETCHYBAR_BIN" --set codex_gap drawing=off \
  --set codex_icon drawing=off \
  --set codex_alert drawing=off updates=off \
  >/dev/null 2>&1 || true
