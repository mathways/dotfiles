#!/bin/sh
# Resize the focused window. Floating (e.g. scratchpad) windows grow/shrink
# around their center; tiled windows change their column extent as before.
# usage: resize.sh width|height <delta>   (delta = fraction of the output, e.g. +0.1 / -0.1)
axis="$1"; d="$2"
info=$(umbriel windows --json | python3 -I -c '
import json,sys
d=float(sys.argv[1])
w=next((w for w in json.load(sys.stdin) if w.get("active")),None)   # "active" = the globally focused window; "focused" is per workspace
print(("float" if w and w["floating"] else "tile"), f"{d/2:+.4f}")' "$d")
mode=${info% *}; half=${info#* }
if [ "$mode" = float ]; then
    if [ "$axis" = width ]; then
        umbriel msg window-modify-width-left "$half"; umbriel msg window-modify-width-right "$half"
    else
        umbriel msg window-modify-height-up "$half"; umbriel msg window-modify-height-down "$half"
    fi
else
    if [ "$axis" = width ]; then umbriel msg window-modify-primary-extent "$d"
    else umbriel msg window-modify-secondary-extent "$d"; fi
fi
