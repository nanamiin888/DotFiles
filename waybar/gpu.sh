#!/bin/sh
for d in /sys/class/drm/card*/device; do
    [ -r "$d/gpu_busy_percent" ] && break
done
usage=$(cat "$d/gpu_busy_percent")
fan=$(cat "$d"/hwmon/hwmon*/fan1_input 2>/dev/null)
printf '{"text": "%s", "tooltip": "%s RPM"}\n' "$usage" "${fan:-N/A}"
