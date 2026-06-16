#!/usr/bin/env bash

killall -q polybar

while pgrep -u $UID -x polybar >/dev/null; do
  sleep 1
done

CONFIG="$HOME/.config/polybar/config.ini"

for monitor in $(polybar --list-monitors | cut -d":" -f1); do
  MONITOR=$monitor polybar --config="$CONFIG" main &
done
