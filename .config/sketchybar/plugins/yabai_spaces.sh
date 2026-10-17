#!/usr/bin/env bash
# Spaces nativos vía yabai: muestra cada Space en su monitor, resalta el
# enfocado y pinta en blanco los que tienen ventanas . Una sola llamada a sketchybar.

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
# El último Space del monitor principal esconde el picker (yabai-mini): no se muestra.
hidden="$(printf '%s\n' "$spaces" | awk '$2 == 1 && $1 > m { m = $1 } END { print m }')"

while read -r sid display focused nwin; do
  [ "$sid" = "$hidden" ] && continue
  # FOCUS lo manda Hammerspoon al pulsar alt-N, antes de que macOS termine la
  # transición: se pinta el destino al instante; yabai confirma después.
  if [ -n "$FOCUS" ]; then
    if [ "$sid" = "$FOCUS" ]; then focused=true; else focused=false; fi
  fi
  shown="$shown$sid "
  # El segundo monitor tiene su propio Space, que se llama A (alt-a).
  lbl="$sid"; [ "$display" != 1 ] && lbl="A"
  # Activo: número dorado en negrita. Con ventanas: blanco. Vacío: tenue.
  font=".AppleSystemUIFont:Regular:13.0"
  if [ "$nwin" -gt 0 ]; then color="$FG"; else color="$FG_SUBTLE"; fi
  if [ "$focused" = "true" ]; then color="$ACTIVE_SPACE"; font=".AppleSystemUIFont:Black:13.0"; fi
  args+=(--set "space.$sid" drawing=on display="$display" label="$lbl" label.color="$color" \
    label.font="$font" label.width=14 padding_left=9 padding_right=9 \
    background.drawing=off label.background.drawing=off)
done <<<"$spaces"

for sid in $(seq 1 "$MAX_SPACES"); do
  [[ "$shown" == *" $sid "* ]] || args+=(--set "space.$sid" drawing=off)
done

sketchybar "${args[@]}"
