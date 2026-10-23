#!/usr/bin/env bash
# CPU y RAM siempre visibles (icono gris si van bien). Disco solo si pide atención (>= 70 %).
# Ámbar desde 70 %, rojo desde 90 %, solo en el icono; el número va en blanco. Un solo script para los tres, así el
# separador "|" se oculta cuando no queda ninguno visible.

source "$CONFIG_DIR/colors.sh"
source "$CONFIG_DIR/icons.sh"

NCPU="$(sysctl -n hw.logicalcpu)"
cpu="$(ps -A -o %cpu= | awk -v n="$NCPU" '{s+=$1} END {v=s/n; if (v>100) v=100; printf "%.0f", v}')"
disk="$(df -k / 2>/dev/null | awk 'NR == 2 && $2 > 0 {printf "%.0f", 100 * ($2 - $4) / $2}')"
ram="$(vm_stat | awk -v total="$(sysctl -n hw.memsize)" '
  /page size of/ { gsub(/[^0-9]/, "", $8); ps=$8 }
  /Pages active/ { a=$3 } /Pages wired down/ { w=$4 } /Pages occupied by compressor/ { c=$5 }
  END { gsub(/\./, "", a); gsub(/\./, "", w); gsub(/\./, "", c); printf "%.0f", (a + w + c) * ps / total * 100 }')"

args=()
any=off
stat() { # item valor icono [always]
  local item="$1" v="${2:-0}" icon="$3" color
  if [ "$v" -ge 90 ]; then color="$DANGER"; elif [ "$v" -ge 70 ]; then color="$WARN"
  elif [ "$4" = always ]; then color="$FG_SUBTLE"; else
    args+=(--set "$item" drawing=off); return; fi
  any=on
  args+=(--set "$item" drawing=on icon="$icon" icon.color="$color" label="${v}%" label.color="$FG")
}
stat cpu "$cpu" "$ICON_CPU" always
stat storage "$disk" "$ICON_STORAGE"
stat memory "$ram" "$ICON_MEMORY" always

sketchybar "${args[@]}" --set right_separator drawing="$any"
