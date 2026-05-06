#!/usr/bin/env bash

source "$CONFIG_DIR/colors.sh"
source "$CONFIG_DIR/icons.sh"

CPU="$(top -l 1 -n 0 2>/dev/null | awk '/CPU usage/ {gsub(/%/, "", $3); gsub(/,/, "", $3); printf "%.0f", $3}')"

if [ "$CPU" = "" ]; then
  CPU="--"
fi

if [ "$CPU" != "--" ] && [ "$CPU" -ge 80 ]; then
  COLOR="$DANGER"
elif [ "$CPU" != "--" ] && [ "$CPU" -ge 60 ]; then
  COLOR="$WARN"
else
  COLOR="$ACTIVE_SPACE"
fi

sketchybar --set "$NAME" icon="$ICON_CPU" icon.color="$COLOR" label="${CPU}%"
