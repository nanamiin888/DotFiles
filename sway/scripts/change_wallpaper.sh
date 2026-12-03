#!/bin/bash
sway_dir="$HOME/.config/sway"
dir="$HOME/Pictures/Wallpapers"
cache="$HOME/.cache/wallthumbs"
mkdir -p "$cache"
shopt -s nullglob nocaseglob

sed -E 's/^icons-enabled=.*/icons-enabled=yes/; s/^line-height=.*/line-height=90px/; s/^lines=.*/lines=6/' \
    "$HOME/.config/fuzzel/fuzzel.ini" > "$cache/fuzzel.ini"

choice=$(for f in "$dir"/*.{png,jpg,jpeg}; do
    name=${f##*/}
    t="$cache/$name.png"
    [[ -f $t && ! $f -nt $t ]] || magick "$f[0]" -thumbnail 160x90^ -gravity center -extent 160x90 "$t"
    printf '%s\0icon\x1f%s\n' "$name" "$t"
done | fuzzel --dmenu --config="$cache/fuzzel.ini") || exit 0
[[ -f $dir/$choice ]] || exit 0

img="$dir/$choice"
echo "output * bg \"$img\" fill" > "$sway_dir/modules/wallpaper"
grep -q 'colorschemes/pywal$' "$sway_dir/modules/custom" && "$sway_dir/scripts/apply_pywal.sh" "$img"
swaymsg reload
