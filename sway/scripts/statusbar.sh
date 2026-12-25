#!/bin/bash
# Catppuccin Mocha
mauve='#cba6f7'
red='#f38ba8'
peach='#fab387'
yellow='#f9e2af'
green='#9ad6cc'
teal='#94e2d5'
sky='#89dceb'
blue='#89b4fa'
lavender='#b4befe'
text='#cdd6f4'
overlay0='#6c7086'

sep="<span foreground='$overlay0'> | </span>"

prev_total=0
prev_idle=0

# Focused window title, kept up to date by sway IPC events
title_file="${XDG_RUNTIME_DIR:-/tmp}/sway-title"
: > "$title_file"

get_title() {
    swaymsg -t get_tree | jq -r '
        .. | select(.focused? == true)
           | select(.type == "con" or .type == "floating_con")
           | .name // ""'
}

(
    get_title > "$title_file"
    swaymsg -t subscribe -m '["window","workspace"]' | while read -r _; do
        get_title > "$title_file"
    done
) &
trap 'kill 0' EXIT

echo '{"version":1,"click_events":true}'
echo '['

# Click handler: middle = play/pause
exec 3<&0
while read -r line; do
    line=${line#,}
    [[ $line == \{* ]] || continue
    IFS=$'\t' read -r name button player < <(
        jq -r '[.name, .button, .instance] | @tsv' <<< "$line")
    [[ $name == media ]] || continue
    case $button in
        2) playerctl -p "$player" play-pause ;;
    esac
done <&3 &

while true; do

    # Title
    title=$(< "$title_file")
    (( ${#title} > 50 )) && title="${title:0:47}..."
    title_sep=""
    [[ -n $title ]] && title_sep="$sep"

    # Time
    time=$(date +'%I:%M %p')

    # Date
    date=$(date +'%A,%b %d')

    # Volume
    volume_output=$(wpctl get-volume @DEFAULT_AUDIO_SINK@)
    volume_converted=$(echo "$volume_output" | awk '{print int($2 * 100)}')
    if echo "$volume_output" | grep -q "\[MUTED\]"; then
        volume_icon=""
    else
        volume_icon=""
    fi
    volume="$volume_icon ${volume_converted}%"

    # RAM
    ram_used=$(free -b | awk '/Mem:/ {printf "%.2fGB", ($2-$7)/1024^3}')
    ram=" ${ram_used}"

    # CPU
    read -r _ u n s i w irq sirq st _ < /proc/stat
    idle=$((i + w))
    total=$((u + n + s + i + w + irq + sirq + st))
    diff_total=$((total - prev_total))
    diff_idle=$((idle - prev_idle))
    if [ "$diff_total" -gt 0 ]; then
        cpu_usage=$(( 100 * (diff_total - diff_idle) / diff_total ))
    else
        cpu_usage=0
    fi
    prev_total=$total
    prev_idle=$idle
    cpu=" ${cpu_usage}%"

    # Status
    if nmcli -t -f TYPE,STATE device | grep -q '^wifi:connected$'; then
        wifi=""
    else
        wifi="󰤮"
    fi
    status="$wifi"

    # Media
    media=""
    player=""
    while read -r p; do
        s=$(playerctl -p "$p" status 2>/dev/null)
        if [[ $s == Playing ]]; then
            player=$p icon="󰐊"
            break
        elif [[ $s == Paused && -z $player ]]; then
            player=$p icon="󰏤"
        fi
    done < <(playerctl -l 2>/dev/null)

    if [[ -n $player ]]; then
        track=$(playerctl -p "$player" metadata --format '{{title}} - {{artist}}' 2>/dev/null)
        (( ${#track} > 40 )) && track="${track:0:37}..."
        media="$icon $track"
    fi

    # Output
    rest="<span foreground='$peach'>$cpu</span>$sep<span foreground='$green'>$ram</span>$sep<span foreground='$mauve'>$volume</span>$sep<span foreground='$blue'>$date</span>  <span foreground='$red'>$time</span> "
    jq -cn --arg t "$title" --arg ts "$title_sep" --arg m "$player" \
           --arg r "$rest" --arg c "$lavender" --arg x "$text" \
      '[ {name:"title", full_text:$t, color:$x,
          separator:false, separator_block_width:0},
         {name:"titlesep", full_text:$ts, markup:"pango",
          separator:false, separator_block_width:0},
         {name:"media", instance:$p, full_text:$m, color:$c,
          separator:false, separator_block_width:0},
         {name:"rest", full_text:$r, markup:"pango",
          separator:false, separator_block_width:0} ]'
    echo ','

    sleep 1
done
