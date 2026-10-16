#!/usr/bin/env bash

source "$CONFIG_DIR/colors.sh"

if [ "$SHOW_FRONT_APP" != "1" ]; then
  exit 0
fi

AEROSPACE="/opt/homebrew/bin/aerospace"

APP="$("$AEROSPACE" list-windows --focused --format '%{app-name}' 2>/dev/null)"

if [ -z "$APP" ]; then
  sketchybar --set spacer.left drawing=off \
             --set chevron drawing=off \
             --set mode_badge drawing=off \
             --set "$NAME" drawing=on label=""
  exit 0
fi

sketchybar --set spacer.left drawing=on \
           --set chevron drawing=on \
           --set "$NAME" drawing=on label="$APP" label.color="$ACTIVE_SPACE"
