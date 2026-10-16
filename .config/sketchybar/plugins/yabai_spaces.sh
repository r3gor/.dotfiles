#!/usr/bin/env bash
# Spaces nativos vía yabai: muestra cada Space en su monitor, resalta el
# enfocado y pinta en blanco los que tienen ventanas ; subraya el activo. Una sola llamada a sketchybar.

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
# El último Space es donde se esconde el picker (yabai-mini): no se muestra.
hidden="$(printf '%s\n' "$spaces" | awk '$1 > m { m = $1 } END { print m }')"

while read -r sid display focused nwin; do
  [ "$sid" = "$hidden" ] && continue
  shown="$shown$sid "
  # Activo: subrayado dorado. Con ventanas: número blanco. Vacío: número tenue.
  if [ "$nwin" -gt 0 ]; then color="$FG"; else color="$FG_SUBTLE"; fi
  if [ "$focused" = "true" ]; then
    color="$FG"; underline=on; font=".AppleSystemUIFont:Black:13.0"; font=".AppleSystemUIFont:Black:13.0"
  else
    underline=off; font=".AppleSystemUIFont:Regular:13.0"
  fi
  args+=(--set "space.$sid" drawing=on display="$display" label="$sid" label.color="$color" \
    label.font="$font" label.width=14 padding_left=7 padding_right=7 \
    background.drawing=off \
    label.background.color="$ACTIVE_SPACE" label.background.height=2 label.background.corner_radius=1 \
    label.background.y_offset=-10 \
    label.background.drawing="$underline")  # al final: asignar color reactiva el fondo
done <<<"$spaces"

for sid in $(seq 1 "$MAX_SPACES"); do
  [[ "$shown" == *" $sid "* ]] || args+=(--set "space.$sid" drawing=off)
done

sketchybar "${args[@]}"
