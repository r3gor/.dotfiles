#!/usr/bin/env bash

source "$CONFIG_DIR/colors.sh"
source "$CONFIG_DIR/icons.sh"

if [ "$SENDER" = "volume_change" ]; then
  VOLUME="$INFO"
else
  VOLUME="$(osascript -e 'output volume of (get volume settings)' 2>/dev/null)"
fi

if [ "$VOLUME" = "" ]; then
  VOLUME="--"
fi

case "$VOLUME" in
  [6-9][0-9]|100) ICON="$ICON_VOLUME_HIGH" ;;
  [3-5][0-9]) ICON="$ICON_VOLUME_MED" ;;
  [1-9]|[1-2][0-9]) ICON="$ICON_VOLUME_LOW" ;;
  *) ICON="$ICON_VOLUME_MUTED" ;;
esac

if [ "$VOLUME" = "0" ] || [ "$VOLUME" = "--" ]; then
  COLOR="$MUTED"
else
  COLOR="$FG"
fi

sketchybar --set "$NAME" icon="$ICON" icon.color="$COLOR" label="$VOLUME%"
