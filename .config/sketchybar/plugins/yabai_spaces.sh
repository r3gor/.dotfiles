#!/usr/bin/env bash
# Spaces nativos vía yabai: muestra cada Space en su monitor, resalta el
# enfocado y pinta en blanco los que tienen ventanas y como · los vacíos. Una sola llamada a sketchybar.

source "$CONFIG_DIR/colors.sh"

YABAI="/opt/homebrew/bin/yabai"
MAX_SPACES=16

# Ventanas por Space sin contar el picker escondido (yabai-mini).
spaces="$(/usr/bin/jq -nr --argjson sp "$("$YABAI" -m query --spaces 2>/dev/null)" \
  --argjson wins "$("$YABAI" -m query --windows 2>/dev/null)" '
  ($wins | map(select(.title | test("^AeroSpace (Mini|Picker)") | not)) | group_by(.space)
    | map({key: (.[0].space | tostring), value: length}) | from_entries) as $n
  | $sp[] | "\(.index) \(.display) \(.["has-focus"]) \($n[.index | tostring] // 0)"')"
[ -z "$spaces" ] && exit 0

args=()
shown=" "
while read -r sid display focused nwin; do
  shown="$shown$sid "
  # Activo: número dorado en negrita. Con ventanas: número blanco. Vacío: "·" tenue.
  label="$sid"
  if [ "$focused" = "true" ]; then
    font=".AppleSystemUIFont:Bold:13.0"; color="$ACTIVE_SPACE"
  elif [ "$nwin" -gt 0 ]; then
    font=".AppleSystemUIFont:Regular:13.0"; color="$FG"
  else
    font=".AppleSystemUIFont:Bold:13.0"; color="$FG_SUBTLE"; label="·"
  fi
  args+=(--set "space.$sid" drawing=on display="$display" label="$label" label.font="$font" label.color="$color" background.drawing=off)
done <<<"$spaces"

for sid in $(seq 1 "$MAX_SPACES"); do
  [[ "$shown" == *" $sid "* ]] || args+=(--set "space.$sid" drawing=off)
done

sketchybar "${args[@]}"
