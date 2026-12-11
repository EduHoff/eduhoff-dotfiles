#!/bin/bash

AREA=$(slurp) || exit 0

QR_DATA=$(grim -g "$AREA" - | zbarimg --raw -q - 2>/dev/null)

if [ -n "$QR_DATA" ]; then
    printf '%s' "$QR_DATA" | wl-copy
    notify-send -- "QR Code Copied" "$QR_DATA"
else
    notify-send -u low -- "QR Code Scanner" "No QR code found in the selected area."
fi
