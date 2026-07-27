#!/usr/bin/env bash

SKETCHYBAR_BIN="${SKETCHYBAR_BIN:-/opt/homebrew/bin/sketchybar}"

if [ ! -x "$SKETCHYBAR_BIN" ]; then
  exit 0
fi

case $(($(date +%s) % 3)) in
  0) DOTS="·" ;;
  1) DOTS="··" ;;
  2) DOTS="···" ;;
esac

"$SKETCHYBAR_BIN" --set "${NAME:-claude_alert}" label="$DOTS" \
  >/dev/null 2>&1 || true
