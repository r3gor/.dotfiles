#!/usr/bin/env bash

source "$CONFIG_DIR/colors.sh"

sketchybar --set "$NAME" icon.color="$ACTIVE_SPACE" label="$(date '+%d %b %H:%M')"
