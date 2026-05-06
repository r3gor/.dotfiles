#!/usr/bin/env bash

source "$CONFIG_DIR/colors.sh"

if [ "$1" = "$FOCUSED_WORKSPACE" ]; then
  sketchybar --set "$NAME" \
    background.drawing=on \
    background.color="$ITEM_BG_ACTIVE" \
    label.color="$FG_ACTIVE"
else
  sketchybar --set "$NAME" \
    background.drawing=off \
    label.color="$FG"
fi
