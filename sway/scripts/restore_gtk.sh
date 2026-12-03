#!/bin/bash
for d in "$HOME/.config/gtk-3.0" "$HOME/.config/gtk-4.0"; do
    grep -qs pywal-generated "$d/gtk.css" || continue
    rm "$d/gtk.css"
    [[ -f $d/gtk.css.orig ]] && mv "$d/gtk.css.orig" "$d/gtk.css"
done
thunar -q

s="$HOME/.config/starship.toml"
if grep -qs pywal-generated "$s" && [[ -f $s.orig ]]; then
    cp "$s.orig" "$s"
fi

k="$HOME/.config/kdeglobals"
if grep -qs '^ColorScheme=Pywal$' "$k" && [[ -f $k.orig ]]; then
    cp "$k.orig" "$k"
fi
systemctl --user try-restart xdg-desktop-portal-gtk
