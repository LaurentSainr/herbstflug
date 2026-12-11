#!/usr/bin/env bash
# i3lock-color: dark gray surface, red ring. No blur, no fluff.
BG=1f1f1f
RING=8a8a8a
ACCENT=e53935
TEXT=d4d4d4

i3lock \
    --color=${BG} \
    --inside-color=${BG} --ring-color=${RING} \
    --insidever-color=${BG} --ringver-color=${ACCENT} \
    --insidewrong-color=${BG} --ringwrong-color=${ACCENT} \
    --keyhl-color=${ACCENT} --bshl-color=${ACCENT} \
    --line-color=00000000 --separator-color=00000000 \
    --verif-color=${TEXT} --wrong-color=${TEXT} --time-color=${TEXT} --date-color=${TEXT} \
    --radius=0 --ring-width=4 \
    --time-size=32 --date-size=14 \
    --verif-text="" --wrong-text="" --noinput-text="" \
    --clock --indicator \
    --pass-media-keys --pass-volume-keys --pass-screen-keys
