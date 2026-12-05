#!/bin/bash

options=("Wi-Fi" "Bluezz" "Sound" "Sleep" "Reboot" "Shutdown")
choice=$(printf '%s\n' "${options[@]}" | fzf --reverse --gap=1 --info=hidden --padding=1,2)
case $choice in
    "Wi-Fi") $HOME/.config/sway/scripts/wifi.sh ;;
    "Bluezz") $HOME/.config/sway/scripts/bluezz.sh ;;
    "Sound") $HOME/.config/sway/scripts/sound.sh ;;
    "Shutdown") shutdown now ;;
    "Sleep") systemctl suspend ;;
    "Reboot") reboot ;;
    *) echo ;;
esac
