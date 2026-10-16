#!/usr/bin/env bash

source "$CONFIG_DIR/colors.sh"
source "$CONFIG_DIR/icons.sh"

CACHE_FILE="/tmp/sketchybar_network.cache"

IFACE="$(route get default 2>/dev/null | awk '/interface:/{print $2}')"
IFACE="${IFACE:-en0}"

read -r IN_BYTES OUT_BYTES <<< "$(netstat -ib 2>/dev/null | awk -v iface="$IFACE" '$1 == iface && $3 ~ /^<Link/ {print $7, $10; exit}')"

NOW="$(date +%s)"

if [ -z "$IN_BYTES" ] || [ -z "$OUT_BYTES" ]; then
  sketchybar --set "$NAME" icon="$ICON_NETWORK" icon.color="$MUTED" label="--"
  exit 0
fi

format_rate() {
  local bytes_per_sec="$1"
  awk -v b="$bytes_per_sec" 'BEGIN {
    if (b >= 1048576) { printf "%4.1fM", b / 1048576 }
    else if (b >= 1024) { printf "%4.0fK", b / 1024 }
    else { printf "%4.0fB", b }
  }'
}

if [ -f "$CACHE_FILE" ]; then
  read -r PREV_TIME PREV_IN PREV_OUT < "$CACHE_FILE"
fi

printf '%s %s %s\n' "$NOW" "$IN_BYTES" "$OUT_BYTES" > "$CACHE_FILE"

if [ -z "$PREV_TIME" ]; then
  sketchybar --set "$NAME" icon="$ICON_NETWORK" icon.color="$FG_SUBTLE" label="…"
  exit 0
fi

ELAPSED=$((NOW - PREV_TIME))
if [ "$ELAPSED" -le 0 ]; then
  exit 0
fi

DOWN_RATE=$(((IN_BYTES - PREV_IN) / ELAPSED))
UP_RATE=$(((OUT_BYTES - PREV_OUT) / ELAPSED))

if [ "$DOWN_RATE" -lt 0 ]; then DOWN_RATE=0; fi
if [ "$UP_RATE" -lt 0 ]; then UP_RATE=0; fi

DOWN_LABEL="$(format_rate "$DOWN_RATE")"
UP_LABEL="$(format_rate "$UP_RATE")"

sketchybar --set "$NAME" icon="$ICON_NETWORK" icon.color="$FG_SUBTLE" label="↓${DOWN_LABEL} ↑${UP_LABEL}"
