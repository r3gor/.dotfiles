#!/usr/bin/env bash
# Modo de la siguiente ventana (alt-t): una pastilla con la letra activa, F o T.
# FLOAT si existe la regla new_float de yabai, TILE si no (sin estado aparte).

if /opt/homebrew/bin/yabai -m rule --list 2>/dev/null | /usr/bin/jq -e 'any(.[]; .label == "new_float")' >/dev/null; then
  mode=F
else
  mode=T
fi
sketchybar --set new_mode.f label="$mode"
