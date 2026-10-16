#!/usr/bin/env bash
# Modo de la siguiente ventana (alt-t): icono de float (󱂬) o tiling (󰙀).
# FLOAT si existe la regla new_float de yabai, TILE si no (sin estado aparte).

if /opt/homebrew/bin/yabai -m rule --list 2>/dev/null | /usr/bin/jq -e 'any(.[]; .label == "new_float")' >/dev/null; then
  mode=󱂬
else
  mode=󰙀
fi
sketchybar --set new_mode.f label="$mode"
