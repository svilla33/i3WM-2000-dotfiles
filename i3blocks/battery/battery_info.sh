#!/bin/sh

BAT_LEVEL=$(cat /sys/class/power_supply/BAT0/capacity 2>/dev/null)
BAT_STATUS=$(cat /sys/class/power_supply/BAT0/status 2>/dev/null)

if [ -z "$BAT_LEVEL" ]
then
    echo " BAT: AC "
    echo "#007872"
else
    if [ "$BAT_STATUS" = "Charging" ]
    then
        echo " BAT: ${BAT_LEVEL}% [CHG] "
        echo "#D0D000"
    else
        if [ "$BAT_LEVEL" -le 15 ]
        then
            echo " BAT: ${BAT_LEVEL}% [LOW] "
            echo "#FA1E44"
        else
            echo " BAT: ${BAT_LEVEL}% "
            echo "#007872"
        fi
    fi
fi
