#!/usr/bin/env bash

source "$CONFIG_DIR/colors.sh"

AEROSPACE="/opt/homebrew/bin/aerospace"
CURRENT_MODE="$("$AEROSPACE" list-modes --current 2>/dev/null)"

if [ "$CURRENT_MODE" = "" ] || [ "$CURRENT_MODE" = "main" ]; then
  sketchybar --set mode_badge drawing=off
  exit 0
fi

MODE_LABEL="$(printf '%s' "$CURRENT_MODE" | tr '[:lower:]' '[:upper:]')"

case "$CURRENT_MODE" in
  service) COLOR="$DANGER" ;;
  resize) COLOR="$WARN" ;;
  *) COLOR="$STATUS_INFO" ;;
esac

sketchybar --set mode_badge \
  drawing=on \
  label="• $MODE_LABEL" \
  label.color="$COLOR" \
  background.drawing=off
