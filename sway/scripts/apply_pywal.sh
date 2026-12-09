#!/bin/bash
if [[ -f "$1" ]]; then
    "$HOME/.local/bin/wal" -n -i "$1" || exit 1
else
    "$HOME/.local/bin/wal" -n --theme "$1" || exit 1
fi
c="$HOME/.cache/wal"
cp "$c/foot.ini" "$HOME/.config/foot/colors.ini"
cp "$c/fuzzel.ini" "$HOME/.config/fuzzel/fuzzel.ini"
cp "$c/mako-config" "$HOME/.config/mako/config"
makoctl reload

for d in "$HOME/.config/gtk-3.0" "$HOME/.config/gtk-4.0"; do
    mkdir -p "$d"
    if [[ ! -f $d/gtk.css ]]; then
        rm -f "$d/gtk.css.orig"
    elif ! grep -q pywal-generated "$d/gtk.css"; then
        cp "$d/gtk.css" "$d/gtk.css.orig"
    fi
    cp "$c/pywal-gtk.css" "$d/gtk.css"
done
thunar -q

#s="$HOME/.config/starship.toml"
#grep -q pywal-generated "$s" || cp "$s" "$s.orig"
#cp "$c/starship.toml" "$s"

cp "$c/swaylock-config" "$HOME/.config/swaylock/config"

k="$HOME/.config/kdeglobals"
grep -q '^ColorScheme=Pywal$' "$k" || cp "$k" "$k.orig"
cp "$c/kdeglobals" "$k"
systemctl --user try-restart xdg-desktop-portal-gtk
