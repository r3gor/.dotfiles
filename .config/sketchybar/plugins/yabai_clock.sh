#!/usr/bin/env bash
# Reloj en español: fecha "Vie 16 oct" (clock) y hora "18:19:00" (clock_time).

d="$(LC_TIME=es_ES.UTF-8 date '+%a %d %b' | tr -d .)"
sketchybar --set "$NAME" label="$(tr '[:lower:]' '[:upper:]' <<<"${d:0:1}")${d:1}" \
  --set clock_time label="$(date '+%H:%M:%S')"
