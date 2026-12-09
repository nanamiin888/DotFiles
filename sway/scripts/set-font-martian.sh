#!/usr/bin/env bash
# set-font.sh - switch sway/pywal, fuzzel, mako, alacritty and GTK fonts to GoMonoNerdFont
set -euo pipefail

FONT="MesloLGMNerdFont"

SWAY_FILE="$HOME/.config/sway/modules/colorschemes/pywal"
FUZZEL_FILE="$HOME/.config/wal/templates/fuzzel.ini"
MAKO_FILE="$HOME/.config/wal/templates/mako-config"
ALACRITTY_FILE="$HOME/.config/alacritty/alacritty.toml"

# Edits a file in place, keeping the existing font size
patch() {
    local file="$1"; shift
    if [[ ! -f "$file" ]]; then
        echo "skip: $file not found" >&2
        return
    fi
    sed -E -i "$@" "$file"
    echo "updated: $file"
}

# sway:   font pango:Old Font 10   ->   font pango:GoMonoNerdFont 10
patch "$SWAY_FILE" \
    "s|^([[:space:]]*font[[:space:]]+pango:).*[[:space:]]([0-9.]+)[[:space:]]*\$|\1${FONT} \2|"

# fuzzel: font=Old Font:size=14   ->   font=GoMonoNerdFont:size=14
patch "$FUZZEL_FILE" \
    "s|^([[:space:]]*font[[:space:]]*=[[:space:]]*)[^:]*|\1${FONT}|"

# mako:   font=Old Font 10   ->   font=GoMonoNerdFont 10
patch "$MAKO_FILE" \
    "s|^([[:space:]]*font[[:space:]]*=).*[[:space:]]([0-9.]+)[[:space:]]*\$|\1${FONT} \2|"

# alacritty: family = "Old Font"   ->   family = "GoMonoNerdFont"
# (covers normal, bold, italic and bold_italic entries)
patch "$ALACRITTY_FILE" \
    "s|(family[[:space:]]*=[[:space:]]*)\"[^\"]*\"|\1\"${FONT}\"|g"

# gsettings: reuse the current size of each key, fall back to 11 / 10
get_size() {
    local cur
    cur=$(gsettings get org.gnome.desktop.interface "$1" 2>/dev/null || true)
    grep -oE '[0-9]+(\.[0-9]+)?' <<<"$cur" | tail -1 || true
}

UI_SIZE=$(get_size font-name);              UI_SIZE=${UI_SIZE:-11}
MONO_SIZE=$(get_size monospace-font-name);  MONO_SIZE=${MONO_SIZE:-10}

gsettings set org.gnome.desktop.interface font-name "${FONT} ${UI_SIZE}"
gsettings set org.gnome.desktop.interface monospace-font-name "${FONT} ${MONO_SIZE}"
echo "gsettings updated"

# Reload so the change shows up immediately
swaymsg reload >/dev/null 2>&1 || true
makoctl reload >/dev/null 2>&1 || true
