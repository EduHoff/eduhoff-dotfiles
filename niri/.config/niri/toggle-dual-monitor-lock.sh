#!/bin/bash

CONFIG_FILE="$HOME/.config/niri/config.kdl"

POSITION_NORMAL="position x=0 y=0"

POSITION_LOCKED="position x=0 y=10000"

if grep -q "$POSITION_LOCKED" "$CONFIG_FILE"; then
    sed -i "s/$POSITION_LOCKED/$POSITION_NORMAL/g" "$CONFIG_FILE"
    notify-send "Mouse Lock" "Dual-monitor mode restored" -i unlock
else
    sed -i "s/$POSITION_NORMAL/$POSITION_LOCKED/g" "$CONFIG_FILE"
    notify-send "Mouse Lock" "Cursor locked to current monitor" -i lock
fi
