#!/usr/bin/env bash

source "$CONFIG_DIR/colors.sh"
source "$CONFIG_DIR/icons.sh"

# Suma del %CPU de todos los procesos / núcleos. `top -l 1` tardaba ~2.5s y
# consumía un núcleo entero cada 5s; ps responde en milisegundos.
NCPU="$(sysctl -n hw.logicalcpu)"
CPU="$(ps -A -o %cpu= | awk -v n="$NCPU" '{s+=$1} END {v=s/n; if (v>100) v=100; printf "%.0f", v}')"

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
