#!/usr/bin/env bash

source "$CONFIG_DIR/colors.sh"
source "$CONFIG_DIR/icons.sh"

CPU="$(top -l 1 -n 0 2>/dev/null | awk '/CPU usage/ {gsub(/%/, "", $3); gsub(/,/, "", $3); printf "%.0f", $3}')"

if [ "$CPU" = "" ]; then
  CPU="--"
fi

if [ "$CPU" != "--" ] && [ "$CPU" -ge 85 ]; then
  COLOR="$DANGER"
elif [ "$CPU" != "--" ] && [ "$CPU" -ge 70 ]; then
  COLOR="$WARN"
elif [ "$CPU" != "--" ] && [ "$CPU" -ge 50 ]; then
  COLOR="$STATUS_INFO"
else
  COLOR="$FG_SUBTLE"
fi

sketchybar --set "$NAME" icon="$ICON_CPU" icon.color="$COLOR" label="${CPU}%"
