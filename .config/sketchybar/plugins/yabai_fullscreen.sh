#!/usr/bin/env bash
# "• FULL" cuando la ventana enfocada está maximizada con alt-f:
# en tiling = zoom-fullscreen de yabai (una sola en tiling no cuenta);
# en float = ocupa el monitor menos
# sketchybar y márgenes (tolerancia para menubar de distinta altura).

source "$CONFIG_DIR/colors.sh"

YABAI=/opt/homebrew/bin/yabai
full="$("$YABAI" -m query --windows --window 2>/dev/null | /usr/bin/jq -r --argjson d "$("$YABAI" -m query --displays --display 2>/dev/null)" '
  if .["has-fullscreen-zoom"] then "true"
  elif (.["is-floating"] and .frame.w >= $d.frame.w - 20 and .frame.h >= $d.frame.h - 90) then "true"
  else "false" end')"

if [ "$full" = "true" ]; then
  sketchybar --set fullscreen_badge drawing=on
else
  sketchybar --set fullscreen_badge drawing=off
fi
