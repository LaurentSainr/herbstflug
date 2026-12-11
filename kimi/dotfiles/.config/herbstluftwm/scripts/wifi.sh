#!/usr/bin/env bash
# Wi-Fi via nmcli; no hardcoded interface names.
if ! command -v nmcli >/dev/null; then
    echo "󰤭"; exit 0
fi
net="$(nmcli -t -f DEVICE,TYPE,STATE dev | awk -F: '$2=="wifi" && $3=="connected" {print $1; exit}')"
if [ -z "$net" ]; then
    echo "󰤭 disconnected"
    exit 0
fi
ssid="$(nmcli -t -f active,ssid dev wifi list | awk -F: '$1=="yes" {print $2; exit}')"
strength="$(nmcli -t -f active,signal dev wifi list | awk -F: '$1=="yes" {print $2; exit}')"
icon="󰤨"
[ "${strength:-0}" -le 60 ] && icon="󰤥"
[ "${strength:-0}" -le 40 ] && icon="󰤢"
[ "${strength:-0}" -le 20 ] && icon="󰤟"
echo "$icon ${ssid:-wifi}"
