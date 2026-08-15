#!/usr/bin/env bash

source "$CONFIG_DIR/colors.sh"

sketchybar --set "$NAME" icon.color="$FG" label="$(date '+%a %d %b   %H:%M:%S')"
