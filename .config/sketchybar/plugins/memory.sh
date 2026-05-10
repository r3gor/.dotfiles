#!/usr/bin/env bash

source "$CONFIG_DIR/colors.sh"
source "$CONFIG_DIR/icons.sh"

TOTAL_BYTES="$(sysctl -n hw.memsize 2>/dev/null)"

if [ "$TOTAL_BYTES" = "" ]; then
  sketchybar --set "$NAME" icon="$ICON_MEMORY" icon.color="$MUTED" label="--%"
  exit 0
fi

MEMORY_PERCENT="$(vm_stat | awk -v total_bytes="$TOTAL_BYTES" '
  /page size of/ {
    gsub(/[^0-9]/, "", $8)
    page_size=$8
  }
  /Pages active/ {
    active=$3
  }
  /Pages wired down/ {
    wired=$4
  }
  /Pages occupied by compressor/ {
    compressed=$5
  }
  END {
    gsub(/\./, "", active)
    gsub(/\./, "", wired)
    gsub(/\./, "", compressed)
    used_bytes=(active + wired + compressed) * page_size
    printf "%.0f", used_bytes / total_bytes * 100
  }
')"

if [ "$MEMORY_PERCENT" -ge 90 ]; then
  COLOR="$DANGER"
elif [ "$MEMORY_PERCENT" -ge 80 ]; then
  COLOR="$WARN"
elif [ "$MEMORY_PERCENT" -ge 65 ]; then
  COLOR="$STATUS_INFO"
else
  COLOR="$FG_SUBTLE"
fi

sketchybar --set "$NAME" icon="$ICON_MEMORY" icon.color="$COLOR" label="${MEMORY_PERCENT}%"
