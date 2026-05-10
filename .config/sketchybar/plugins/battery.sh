#!/usr/bin/env bash

source "$CONFIG_DIR/colors.sh"
source "$CONFIG_DIR/icons.sh"

PERCENTAGE="$(pmset -g batt | grep -Eo "\d+%" | cut -d% -f1)"
CHARGING="$(pmset -g batt | grep 'AC Power')"

if [ "$PERCENTAGE" = "" ]; then
  exit 0
fi

case "${PERCENTAGE}" in
  9[0-9]|100) ICON="$ICON_BATTERY_FULL" ;;
  [6-8][0-9]) ICON="$ICON_BATTERY_HIGH" ;;
  [3-5][0-9]) ICON="$ICON_BATTERY_MED" ;;
  [1-2][0-9]) ICON="$ICON_BATTERY_LOW" ;;
  *) ICON="$ICON_BATTERY_EMPTY" ;;
esac

if [ "$CHARGING" != "" ]; then
  ICON="$ICON_BATTERY_CHARGING"
  COLOR="$STATUS_INFO"
elif [ "$PERCENTAGE" -lt 20 ]; then
  COLOR="$DANGER"
elif [ "$PERCENTAGE" -lt 40 ]; then
  COLOR="$WARN"
elif [ "$PERCENTAGE" -lt 60 ]; then
  COLOR="$STATUS_INFO"
else
  COLOR="$OK"
fi

sketchybar --set "$NAME" icon="$ICON" icon.color="$COLOR" label="${PERCENTAGE}%"
