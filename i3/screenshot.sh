#!/bin/bash

SHOT_DIR="$HOME/Pictures/Screenshots"
mkdir -p "$SHOT_DIR"

if [ "$1" = "region" ]; then
    FILENAME="$SHOT_DIR/screenshot_$(date +%Y%m%d_%H%M%S).png"
    maim -s "$FILENAME"
else
    FILENAME="$SHOT_DIR/screenshot_$(date +%Y%m%d_%H%M%S).png"
    maim "$FILENAME"
fi

if [ -f "$FILENAME" ]; then
    notify-send -i image-x-generic "Screenshot" "Guardado en $FILENAME"
    xclip -selection clipboard -t image/png < "$FILENAME"
fi
