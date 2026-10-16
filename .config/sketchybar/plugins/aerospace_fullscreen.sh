#!/usr/bin/env bash

source "$CONFIG_DIR/colors.sh"

AEROSPACE="/opt/homebrew/bin/aerospace"
IS_FULLSCREEN="$("$AEROSPACE" list-windows --focused --format '%{window-is-fullscreen}' 2>/dev/null)"

if [ "$IS_FULLSCREEN" != "true" ]; then
  sketchybar --set fullscreen_badge drawing=off
  exit 0
fi

sketchybar --set fullscreen_badge \
  drawing=on \
  label="• FULL" \
  label.color="$WARN" \
  background.drawing=off
