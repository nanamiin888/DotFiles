#!/bin/bash
# Picks the playing player first, otherwise a paused one (same logic as your swaybar script)
player=""
icon=""
while read -r p; do
    s=$(playerctl -p "$p" status 2>/dev/null)
    if [[ $s == Playing ]]; then
        player=$p icon="󰐊"
        break
    elif [[ $s == Paused && -z $player ]]; then
        player=$p icon="󰏤"
    fi
done < <(playerctl -l 2>/dev/null)

# Click handler: media.sh toggle
if [[ $1 == toggle ]]; then
    [[ -n $player ]] && playerctl -p "$player" play-pause
    exit 0
fi

if [[ -z $player ]]; then
    echo '{"text":"","class":"empty"}'
    exit 0
fi

track=$(playerctl -p "$player" metadata --format '{{title}} - {{artist}}' 2>/dev/null)
(( ${#track} > 40 )) && track="${track:0:37}..."
jq -cn --arg t "$icon $track" '{text:$t, class:"media"}'
