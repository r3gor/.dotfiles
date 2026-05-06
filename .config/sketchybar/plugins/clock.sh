#!/usr/bin/env bash

source "$CONFIG_DIR/colors.sh"

sketchybar --set "$NAME" icon.color="$ACCENT" label="$(date '+%d %b %H:%M')"
