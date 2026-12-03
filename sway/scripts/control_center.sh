#!/bin/bash

options=("Wi-Fi" "Bluezz" "Sound" "Change Wallpaper" "Shutdown" "Reboot" "Quit")
choice=$(printf '%s\n' "${options[@]}" | fzf --reverse --gap=1 --info=hidden --padding=1,3)
case $choice in
    "Wi-Fi") $HOME/.config/sway/scripts/wifi.sh ;;
    "Bluezz") $HOME/.config/sway/scripts/bluezz.sh ;;
    "Sound") $HOME/.config/sway/scripts/sound.sh ;;
    "Change Wallpaper") $HOME/.config/sway/scripts/change_wallpaper.sh ;;
    "Shutdown") shutdown now ;;
    "Reboot") reboot ;;
    *) echo ;;
esac
