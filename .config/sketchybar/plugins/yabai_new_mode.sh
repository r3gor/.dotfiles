#!/usr/bin/env bash
# Modo de la siguiente ventana (alt-t): "F T", se ilumina la activa.
# FLOAT si existe la regla new_float de yabai, TILE si no (sin estado aparte).

source "$CONFIG_DIR/colors.sh"

on=(label.color="$ACTIVE_SPACE" label.font=".AppleSystemUIFont:Bold:13.0")
off=(label.color="$FG_SUBTLE" label.font=".AppleSystemUIFont:Regular:13.0")

if /opt/homebrew/bin/yabai -m rule --list 2>/dev/null | /usr/bin/jq -e 'any(.[]; .label == "new_float")' >/dev/null; then
  sketchybar --set new_mode.f "${on[@]}" --set new_mode.t "${off[@]}"
else
  sketchybar --set new_mode.f "${off[@]}" --set new_mode.t "${on[@]}"
fi
