#!/usr/bin/env bash

source "$CONFIG_DIR/colors.sh"

INTERNAL_MONITOR="Built-in Retina Display"
AEROSPACE="/opt/homebrew/bin/aerospace"

contains_workspace() {
  local needle="$1"
  local haystack="$2"

  grep -qx "$needle" <<<"$haystack"
}

display_ids="$(sketchybar --query displays 2>/dev/null)"
internal_display="$(awk -F: '
  /"arrangement-id"/ {
    gsub(/[^0-9]/, "", $2)
    arrangement_id = $2
  }
  /"DirectDisplayID":1/ {
    print arrangement_id
    exit
  }
' <<<"$display_ids")"
external_display="$(awk -F: '
  /"arrangement-id"/ {
    gsub(/[^0-9]/, "", $2)
    arrangement_id = $2
  }
  /"DirectDisplayID"/ && $0 !~ /"DirectDisplayID":1/ {
    print arrangement_id
    exit
  }
' <<<"$display_ids")"

internal_display="${internal_display:-1}"
external_display="${external_display:-$internal_display}"

focused_workspace="${FOCUSED_WORKSPACE:-$("$AEROSPACE" list-workspaces --focused 2>/dev/null)}"
workspace_map="$("$AEROSPACE" list-workspaces --all --format '%{workspace}|%{monitor-name}' 2>/dev/null)"
workspaces_with_windows="$("$AEROSPACE" list-windows --all --format '%{workspace}' 2>/dev/null | sort -u)"
all_workspaces=""
internal_workspaces=""
external_workspaces=""
focused_monitor_name=""

while IFS='|' read -r sid monitor_name; do
  [ -z "$sid" ] && continue
  [ "$sid" = "Z" ] && continue

  all_workspaces="${all_workspaces}${all_workspaces:+$'\n'}${sid}"

  if [ "$monitor_name" = "$INTERNAL_MONITOR" ]; then
    internal_workspaces="${internal_workspaces}${internal_workspaces:+$'\n'}${sid}"
  else
    external_workspaces="${external_workspaces}${external_workspaces:+$'\n'}${sid}"
  fi

  if [ "$sid" = "$focused_workspace" ]; then
    focused_monitor_name="$monitor_name"
  fi
done <<<"$workspace_map"

if [ -z "$all_workspaces" ]; then
  all_workspaces="$(seq 1 10)"
fi

if [ -z "$internal_workspaces" ] && [ -z "$external_workspaces" ]; then
  internal_workspaces="$(seq 1 5)"
  external_workspaces="$(seq 6 10)"
fi

while IFS= read -r sid; do
  [ -z "$sid" ] && continue

  if contains_workspace "$sid" "$internal_workspaces"; then
    sketchybar --set "space.internal.$sid" display="$internal_display" drawing=on
  else
    sketchybar --set "space.internal.$sid" drawing=off
  fi

  if contains_workspace "$sid" "$external_workspaces"; then
    sketchybar --set "space.external.$sid" display="$external_display" drawing=on
  else
    sketchybar --set "space.external.$sid" drawing=off
  fi

  label="$sid"
  contains_workspace "$sid" "$workspaces_with_windows" && label="•${sid}"

  if [ "$sid" = "$focused_workspace" ]; then
    sketchybar --set "space.internal.$sid" \
      label="$label" \
      background.drawing=off \
      label.font=".AppleSystemUIFont:Bold:13.0" \
      label.color="$ACTIVE_SPACE"
    sketchybar --set "space.external.$sid" \
      label="$label" \
      background.drawing=off \
      label.font=".AppleSystemUIFont:Bold:13.0" \
      label.color="$ACTIVE_SPACE"
  else
    sketchybar --set "space.internal.$sid" \
      label="$label" \
      background.drawing=off \
      label.font=".AppleSystemUIFont:Regular:13.0" \
      label.color="$FG_SUBTLE"
    sketchybar --set "space.external.$sid" \
      label="$label" \
      background.drawing=off \
      label.font=".AppleSystemUIFont:Regular:13.0" \
      label.color="$FG_SUBTLE"
  fi
done <<<"$all_workspaces"

if [ "$internal_display" = "$external_display" ]; then
  sketchybar --set spaces.internal background.drawing=off \
             --set spaces.external background.drawing=off
elif [ "$focused_monitor_name" = "$INTERNAL_MONITOR" ]; then
  sketchybar --set spaces.internal display="$internal_display" background.drawing=off \
             --set spaces.external display="$external_display" background.drawing=on
else
  sketchybar --set spaces.internal display="$internal_display" background.drawing=on \
             --set spaces.external display="$external_display" background.drawing=off
fi
