#!/bin/bash
sway_dir="$HOME/.config/sway"

if [[ -z $1 ]]; then
    exec "$HOME/.local/bin/waypaper"
fi

img="$1"
echo "output * bg \"$img\" fill" > "$sway_dir/modules/wallpaper"
#grep -q 'colorschemes/pywal$' "$sway_dir/modules/custom" && "$sway_dir/scripts/apply_pywal.sh" "$img"
swaymsg reload
