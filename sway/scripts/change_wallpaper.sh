#!/bin/bash
sway_dir="$HOME/.config/sway"

img=$(zenity --file-selection --title="Select an image" --file-filter='Images | *.png *.jpg *.jpeg') || exit 0
echo "output * bg \"$img\" fill" > "$sway_dir/modules/wallpaper"

if grep -q 'colorschemes/pywal$' "$sway_dir/modules/custom"; then
    "$sway_dir/scripts/apply_pywal.sh" "$img"
fi
sway reload
