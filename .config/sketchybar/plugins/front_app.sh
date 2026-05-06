#!/usr/bin/env bash

source "$CONFIG_DIR/colors.sh"

AEROSPACE="/opt/homebrew/bin/aerospace"

APP="$("$AEROSPACE" list-windows --focused --format '%{app-name}' 2>/dev/null)"

if [ -z "$APP" ]; then
  sketchybar --set spacer.left drawing=off \
             --set chevron drawing=off \
             --set "$NAME" drawing=on label="" \
             --set active_app background.drawing=off
  exit 0
fi

sketchybar --set spacer.left drawing=on \
           --set chevron drawing=on \
           --set "$NAME" drawing=on label="$APP" label.color="$ACTIVE_SPACE" \
           --set active_app background.drawing=on
