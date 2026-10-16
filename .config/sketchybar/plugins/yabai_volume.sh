#!/usr/bin/env bash
# Volumen: oculto salvo al cambiarlo (unos segundos) o si está en silencio.

source "$CONFIG_DIR/colors.sh"
source "$CONFIG_DIR/icons.sh"

if [ "$SENDER" = "volume_change" ]; then VOLUME="$INFO"
else VOLUME="$(osascript -e 'output volume of (get volume settings)' 2>/dev/null)"; fi
[ -z "$VOLUME" ] && exit 0

case "$VOLUME" in
  [6-9][0-9]|100) ICON="$ICON_VOLUME_HIGH" ;;
  [3-5][0-9]) ICON="$ICON_VOLUME_MED" ;;
  [1-9]|[1-2][0-9]) ICON="$ICON_VOLUME_LOW" ;;
  *) ICON="$ICON_VOLUME_MUTED" ;;
esac

if [ "$VOLUME" = "0" ]; then
  sketchybar --set "$NAME" drawing=on icon="$ICON" icon.color="$MUTED" label="0%"
  exit 0
fi

sketchybar --set "$NAME" drawing=on icon="$ICON" icon.color="$FG" label="$VOLUME%"
# Ocultar a los 3 s, salvo que haya habido otro cambio entre medio.
stamp="$(date +%s%N)"; echo "$stamp" > /tmp/sketchybar_volume_stamp
( sleep 3; [ "$(cat /tmp/sketchybar_volume_stamp 2>/dev/null)" = "$stamp" ] && sketchybar --set "$NAME" drawing=off ) &
