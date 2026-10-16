#!/usr/bin/env bash
# Puntos por ventana del Space actual: 󰐾 enfocada, 󱑚 oculta/minimizada, 󰐽 resto.
# yabai ya expone is-hidden/is-minimized: no hace falta consultar System Events.

source "$CONFIG_DIR/colors.sh"

[ "$SHOW_WINDOW_COUNT" != "1" ] && exit 0

dots="$(/opt/homebrew/bin/yabai -m query --windows --space 2>/dev/null | /usr/bin/jq -r '
  [ .[] | select(.subrole == "AXStandardWindow")
        | if .["has-focus"] then "󰐾"
          elif (.["is-hidden"] or .["is-minimized"]) then "󱑚"
          else "󰐽" end ] | join(" ")')"

sketchybar --set window_count icon.drawing=off label.font="JetBrainsMono Nerd Font:Bold:14.0" label.color="$FG" label="${dots:-–}"
