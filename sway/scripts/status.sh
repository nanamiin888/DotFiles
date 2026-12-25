#!/bin/sh
# ~/.config/sway/status.sh
swaymsg -t subscribe -m '["window"]' | jq --unbuffered -r \
  '.container.name // ""' | while read -r title; do
    echo "$title | $(date +'%a %H:%M')"
done
