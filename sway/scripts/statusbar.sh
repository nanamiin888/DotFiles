#!/bin/bash
prev_total=0
prev_idle=0
while true; do

    # Time
    time=$(date +'%H:%M')

    # Date
    date=$(date +'%A,%b %d')

    # Volume
    volume_output=$(wpctl get-volume @DEFAULT_AUDIO_SINK@)
    volume_converted=$(echo "$volume_output" | awk '{print int($2 * 100)}')
    if echo "$volume_output" | grep -q "\[MUTED\]"; then
        volume_icon="󰝟"
    else
        volume_icon="󱄠"
    fi
    volume="$volume_icon ${volume_converted}%"

    # RAM
    ram_usage=$(free -b | awk '/Mem:/ {printf "%.2fGB\n", ($2-$7)/1024^3}')
    ram="$ram_usage"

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
    cpu="󰍛 ${cpu_usage}%"

    # Status
    if nmcli -t -f TYPE,STATE device | grep -q '^wifi:connected$'; then
        wifi="󰤥"
    else
        wifi="󰤮"
    fi
    status="$wifi"

   # Media
   media=""
   while read -r p; do
    [[ "$(playerctl -p "$p" status 2>/dev/null)" == "Playing" ]] || continue
    track=$(playerctl -p "$p" metadata --format '{{title}} - {{artist}}' 2>/dev/null)
    media="󰲸 ${track:0:40}"
    break
  done < <(playerctl -l 2>/dev/null)

  # Weather
#  weather=$(< /tmp/weather)

    # Output
    echo "${media:+$media  }$cpu  $ram  $volume  $date  $time  $status  "
    sleep 1

done
