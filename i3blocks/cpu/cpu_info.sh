#!/bin/sh
CPU_USAGE=$(top -bn1 | grep "Cpu(s)" | awk '{printf "%.1f%%", $2+$4}')
TEMP=$(cat /sys/class/thermal/thermal_zone*/temp 2>/dev/null | head -1)
if [ -n "$TEMP" ]; then
    TEMP_C=$((TEMP / 1000))
    echo " CPU: $CPU_USAGE @ ${TEMP_C}°C "
else
    echo " CPU: $CPU_USAGE "
fi
