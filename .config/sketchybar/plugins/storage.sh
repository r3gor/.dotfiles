#!/usr/bin/env bash

source "$CONFIG_DIR/colors.sh"
source "$CONFIG_DIR/icons.sh"

# APFS volumes share free space: measure container usage, not root-volume usage.
STORAGE_PERCENT="$(df -k / 2>/dev/null | awk 'NR == 2 && $2 > 0 {printf "%.0f", 100 * ($2 - $4) / $2}')"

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
