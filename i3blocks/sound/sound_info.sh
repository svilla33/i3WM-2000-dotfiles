#!/bin/sh

SOUND_LEVEL=$(pactl get-sink-volume @DEFAULT_SINK@ | awk '{print $5}' | tr -d '%')
MUTED=$(pactl get-sink-mute @DEFAULT_SINK@ | awk '{print $2}')

if [ "$MUTED" = "yes" ]; then
    echo "VOL: MUTE"
else
    echo "VOL: ${SOUND_LEVEL}%"
fi
