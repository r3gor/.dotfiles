#!/usr/bin/env bash

source "$CONFIG_DIR/colors.sh"

INTERNAL_MONITOR="Built-in Retina Display"
AEROSPACE="/opt/homebrew/bin/aerospace"

contains_workspace() {
  local needle="$1"
  local haystack="$2"

  grep -qx "$needle" <<<"$haystack"
}

focused_workspace="${FOCUSED_WORKSPACE:-$("$AEROSPACE" list-workspaces --focused 2>/dev/null)}"
workspace_map="$("$AEROSPACE" list-workspaces --all --format '%{workspace}|%{monitor-name}' 2>/dev/null)"
all_workspaces=""
internal_workspaces=""
external_workspaces=""

while IFS='|' read -r sid monitor_name; do
  [ -z "$sid" ] && continue

  all_workspaces="${all_workspaces}${all_workspaces:+$'\n'}${sid}"

  if [ "$monitor_name" = "$INTERNAL_MONITOR" ]; then
    internal_workspaces="${internal_workspaces}${internal_workspaces:+$'\n'}${sid}"
  else
    external_workspaces="${external_workspaces}${external_workspaces:+$'\n'}${sid}"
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
    sketchybar --set "space.internal.$sid" drawing=on
  else
    sketchybar --set "space.internal.$sid" drawing=off
  fi

  if contains_workspace "$sid" "$external_workspaces"; then
    sketchybar --set "space.external.$sid" drawing=on
  else
    sketchybar --set "space.external.$sid" drawing=off
  fi

  if [ "$sid" = "$focused_workspace" ]; then
    sketchybar --set "space.internal.$sid" \
      background.drawing=off \
      label.font="JetBrainsMono Nerd Font:Bold:14.0" \
      label.color="$ACTIVE_SPACE"
    sketchybar --set "space.external.$sid" \
      background.drawing=off \
      label.font="JetBrainsMono Nerd Font:Bold:14.0" \
      label.color="$ACTIVE_SPACE"
  else
    sketchybar --set "space.internal.$sid" \
      background.drawing=off \
      label.font="JetBrainsMono Nerd Font:Medium:14.0" \
      label.color="$FG_SUBTLE"
    sketchybar --set "space.external.$sid" \
      background.drawing=off \
      label.font="JetBrainsMono Nerd Font:Medium:14.0" \
      label.color="$FG_SUBTLE"
  fi
done <<<"$all_workspaces"
