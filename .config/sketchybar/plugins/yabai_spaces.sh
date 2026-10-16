#!/usr/bin/env bash
# Spaces nativos vía yabai: muestra cada Space en su monitor, resalta el
# enfocado y pinta en blanco los que tienen ventanas. Una sola llamada a sketchybar.

source "$CONFIG_DIR/colors.sh"

YABAI="/opt/homebrew/bin/yabai"
MAX_SPACES=16

spaces="$("$YABAI" -m query --spaces 2>/dev/null | /usr/bin/jq -r '.[] | "\(.index) \(.display) \(.["has-focus"]) \(.windows | length)"')"
[ -z "$spaces" ] && exit 0

args=()
shown=" "
while read -r sid display focused nwin; do
  shown="$shown$sid "
  if [ "$focused" = "true" ]; then
    font=".AppleSystemUIFont:Bold:13.0"; color="$ACTIVE_SPACE"
  elif [ "$nwin" -gt 0 ]; then
    font=".AppleSystemUIFont:Regular:13.0"; color="$FG"
  else
    font=".AppleSystemUIFont:Regular:13.0"; color="$FG_SUBTLE"
  fi
  args+=(--set "space.$sid" drawing=on display="$display" label="$sid" label.font="$font" label.color="$color" background.drawing=off)
done <<<"$spaces"

for sid in $(seq 1 "$MAX_SPACES"); do
  [[ "$shown" == *" $sid "* ]] || args+=(--set "space.$sid" drawing=off)
done

sketchybar "${args[@]}"
