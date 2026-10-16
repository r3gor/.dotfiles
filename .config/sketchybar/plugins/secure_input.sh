#!/usr/bin/env bash
# Muestra un candado cuando macOS tiene Secure Input activo (bloquea los atajos
# globales de AeroSpace/Hammerspoon) y qué app lo activó. Oculto el resto del tiempo.

source "$CONFIG_DIR/colors.sh"

PID="$(ioreg -n Root -d1 -w0 2>/dev/null \
  | grep -o '"kCGSSessionSecureInputPID"=[0-9]*' | head -1 | cut -d= -f2)"

if [ -z "$PID" ] || [ "$PID" = "0" ]; then
  sketchybar --set "$NAME" drawing=off
  exit 0
fi

APP="$(ps -p "$PID" -o comm= 2>/dev/null | sed 's#.*/##')"

sketchybar --set "$NAME" \
  drawing=on \
  icon="󰌾" \
  icon.color="$WARN" \
  label="${APP:-Secure Input}" \
  label.color="$WARN"
