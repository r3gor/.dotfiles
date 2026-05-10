#!/usr/bin/env bash

source "$CONFIG_DIR/colors.sh"
source "$CONFIG_DIR/icons.sh"

STORAGE_PERCENT="$(df -H / 2>/dev/null | awk 'NR == 2 {gsub(/%/, "", $5); print $5}')"

if [ "$STORAGE_PERCENT" = "" ]; then
  sketchybar --set "$NAME" icon="$ICON_STORAGE" icon.color="$MUTED" label="--%"
  exit 0
fi

if [ "$STORAGE_PERCENT" -ge 90 ]; then
  COLOR="$DANGER"
elif [ "$STORAGE_PERCENT" -ge 80 ]; then
  COLOR="$WARN"
elif [ "$STORAGE_PERCENT" -ge 70 ]; then
  COLOR="$STATUS_INFO"
else
  COLOR="$FG_SUBTLE"
fi

sketchybar --set "$NAME" icon="$ICON_STORAGE" icon.color="$COLOR" label="${STORAGE_PERCENT}%"
