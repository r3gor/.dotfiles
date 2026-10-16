#!/usr/bin/env bash
# Reloj en español: "Vie 16 oct   18:19:00".

source "$CONFIG_DIR/colors.sh"

d="$(LC_TIME=es_ES.UTF-8 date '+%a %d %b   %H:%M:%S' | tr -d .)"
sketchybar --set "$NAME" icon.color="$FG" label="$(tr '[:lower:]' '[:upper:]' <<<"${d:0:1}")${d:1}"
