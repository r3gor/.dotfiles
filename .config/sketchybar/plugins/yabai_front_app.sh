#!/usr/bin/env bash
# Nombre de la app enfocada. En front_app_switched sketchybar lo pasa en $INFO.

source "$CONFIG_DIR/colors.sh"

[ "$SHOW_FRONT_APP" != "1" ] && exit 0

APP="$INFO"
if [ "$SENDER" != "front_app_switched" ]; then
  APP="$(/opt/homebrew/bin/yabai -m query --windows --window 2>/dev/null | /usr/bin/jq -r '.app // empty')"
fi

if [ -z "$APP" ]; then
  sketchybar --set spacer.left drawing=off --set chevron drawing=off --set "$NAME" drawing=on label=""
  exit 0
fi

sketchybar --set spacer.left drawing=on --set chevron drawing=on --set "$NAME" drawing=on label="$APP" label.color="$ACTIVE_SPACE"
