#!/usr/bin/env bash

source "$CONFIG_DIR/colors.sh"

if [ "$SHOW_WINDOW_COUNT" != "1" ]; then
  exit 0
fi

AEROSPACE="/opt/homebrew/bin/aerospace"
CACHE_FILE="/tmp/sketchybar_hidden_pids.cache"

# The System Events query is slow (~400ms), so it only runs on the periodic
# poll (routine), never on the interactive front_app_switched/workspace
# change events, to keep focus switches snappy.
if [ "$SENDER" = "routine" ]; then
  osascript -e '
  tell application "System Events"
    set ps to unix id of every process whose background only is false
    set vs to visible of every process whose background only is false
    set out to ""
    repeat with i from 1 to count of ps
      set out to out & (item i of ps) & "|" & (item i of vs as string) & linefeed
    end repeat
    return out
  end tell' > "${CACHE_FILE}.tmp" 2>/dev/null && mv "${CACHE_FILE}.tmp" "$CACHE_FILE"
fi

VISIBILITY_MAP="$(cat "$CACHE_FILE" 2>/dev/null)"

FOCUSED_ID="$("$AEROSPACE" list-windows --focused --format '%{window-id}' 2>/dev/null)"

is_hidden() {
  local pid="$1"
  local state
  state="$(grep -F -m1 "${pid}|" <<< "$VISIBILITY_MAP" | cut -d'|' -f2)"
  [ "$state" = "false" ]
}

DOTS=""
while IFS='|' read -r wid pid; do
  [ -z "$wid" ] && continue
  if [ -n "$DOTS" ]; then
    DOTS="$DOTS "
  fi
  if [ "$wid" = "$FOCUSED_ID" ]; then
    DOTS="${DOTS}󰐾"
  elif is_hidden "$pid"; then
    DOTS="${DOTS}󱑚"
  else
    DOTS="${DOTS}󰐽"
  fi
done <<< "$("$AEROSPACE" list-windows --workspace focused --format '%{window-id}|%{app-pid}' 2>/dev/null)"

sketchybar --set window_count icon.drawing=off label.font="JetBrainsMono Nerd Font:Bold:14.0" label.color="$FG" label="${DOTS:-–}"
