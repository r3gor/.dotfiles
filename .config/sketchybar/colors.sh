#!/usr/bin/env bash

export SKETCHYBAR_THEME="dark"

# Focused app name is already shown in the native menubar, off by default.
# Set SHOW_FRONT_APP=1 (env, or here) to show it in sketchybar too.
export SHOW_FRONT_APP="${SHOW_FRONT_APP:-0}"

# Window count widget for the focused workspace (replacement being trialed
# for the front app name). Set to 0 to hide.
export SHOW_WINDOW_COUNT="${SHOW_WINDOW_COUNT:-1}"

if [ "$SKETCHYBAR_THEME" = "native" ]; then
  export BAR_COLOR=0x88f5f5f7
  export BAR_TRANSPARENT=0x66e8e8ed
  export BAR_HEIGHT=28
  export BAR_MARGIN=0
  export BAR_Y_OFFSET=0
  export BAR_CORNER_RADIUS=0
  export BAR_BLUR_RADIUS=20
  export BAR_SHADOW=on

  export SECTION_BG=0x00000000
  export ITEM_BG=0x00000000
  export ITEM_BG_ACTIVE=0x00000000
  export ITEM_BORDER=0x00000000

  export FG=0xff000000
  export FG_ACTIVE=0xff000000
  export FG_SUBTLE=0xff6e6e73
  export MUTED=0xffc7c7cc
  export ACCENT=0xff000000
  export ACTIVE_SPACE=0xff000000
  export OK=0xff248a3d
  export STATUS_INFO=0xff007aff
  export WARN=0xffbf6a02
  export DANGER=0xffd70015

elif [ "$SKETCHYBAR_THEME" = "light" ]; then
  export BAR_COLOR=0xddf5f5f7
  export BAR_TRANSPARENT=0x00000000
  export BAR_HEIGHT=36
  export BAR_MARGIN=0
  export BAR_Y_OFFSET=0
  export BAR_CORNER_RADIUS=10
  export BAR_BLUR_RADIUS=20
  export BAR_SHADOW=on

  export SECTION_BG=0xdde8e8ed
  export ITEM_BG=0x66ffffff
  export ITEM_BG_ACTIVE=0xff007aff
  export ITEM_BORDER=0x337d7d86

  export FG=0xff000000
  export FG_ACTIVE=0xff000000
  export FG_SUBTLE=0xff6e6e73
  export MUTED=0xffc7c7cc
  export ACCENT=0xff000000
  export ACTIVE_SPACE=0xff000000
  export OK=0xff248a3d
  export STATUS_INFO=0xff007aff
  export WARN=0xffbf6a02
  export DANGER=0xffd70015

elif [ "$SKETCHYBAR_THEME" = "dark" ]; then
  export BAR_COLOR=0x991b1d2b
  export BAR_TRANSPARENT=0xF0000000
  # export BAR_TRANSPARENT=0x00000000
  export BAR_HEIGHT=30
  export BAR_MARGIN=0
  export BAR_Y_OFFSET=0
  export BAR_CORNER_RADIUS=0
  export BAR_BLUR_RADIUS=0
  export BAR_SHADOW=off

  export SECTION_BG=0xF0000000
  export ITEM_BG=0x335a5248
  export ITEM_BG_ACTIVE=0xffffcc33
  export ITEM_BORDER=0x225a5248

  export FG=0xffffffff
  export FG_ACTIVE=0xff1b1d2b
  export FG_SUBTLE=0xff7d86a8
  export MUTED=0xff5a5248
  export ACCENT=0xffffcc33
  export ACTIVE_SPACE=0xffffcc33
  export OK=0xffc3e88d
  export STATUS_INFO=0xffffffff
  export WARN=0xffffc777
  export DANGER=0xffff757f
else
  echo "Unknown SKETCHYBAR_THEME: $SKETCHYBAR_THEME" >&2
  exit 1
fi
