#!/usr/bin/env bash
# Keep Noctalia's wallpaper (and so its palette, lock screen, greeter) in step with skwd-wall.
# For each connected output, take a still of skwd's current wallpaper and hand it to
# `noctalia msg wallpaper-set`. Run once, or as `skwd-to-noctalia.sh --watch`.
set -u
CACHE="${XDG_CACHE_HOME:-$HOME/.cache}/skwd-noctalia"
WORKSHOP="$HOME/.local/share/Steam/steamapps/workshop/content/431960"
SKWD_THUMBS="${XDG_CACHE_HOME:-$HOME/.cache}/skwd-wall-v2/we-thumbs"
mkdir -p "$CACHE"

still_for() {  # type path we_id -> prints a still image path, or nothing
    local type="$1" path="$2" we="$3" out
    case "$type" in
        we)
            out="$CACHE/we-$we.png"
            [ -s "$out" ] && { echo "$out"; return; }
            # skwd's own 16:9 thumbnail first (640x360); Workshop preview (often tiny/square) as fallback.
            if [ -f "$SKWD_THUMBS/$we.webp" ] && magick "$SKWD_THUMBS/$we.webp" "$out" 2>/dev/null; then echo "$out"; return; fi
            local dir="$WORKSHOP/$we" prev
            prev=$(python3 -I -c 'import json,sys; print(json.load(open(sys.argv[1])).get("preview",""))' "$dir/project.json" 2>/dev/null)
            [ -n "$prev" ] && [ -f "$dir/$prev" ] && magick "$dir/$prev[0]" "$out" 2>/dev/null && echo "$out"
            ;;
        *)
            [ -f "$path" ] || return
            case "${path,,}" in
                *.mp4|*.webm|*.mkv|*.mov|*.gif)
                    out="$CACHE/vid-$(printf '%s' "$path" | md5sum | cut -c1-12).png"
                    [ -s "$out" ] || ffmpeg -loglevel error -y -ss 1 -i "$path" -frames:v 1 "$out" || return
                    echo "$out" ;;
                *) echo "$path" ;;
            esac
            ;;
    esac
}

sync_once() {
    skwd-helm current --json 2>/dev/null | python3 -I -c '
import json,sys
for o in json.load(sys.stdin).get("outputs",[]):
    if o.get("connected"):
        print("|".join([o["name"], o.get("type",""), o.get("path",""), o.get("we_id","")]))' |
    while IFS="|" read -r out type path we; do
        img=$(still_for "$type" "$path" "$we")
        [ -n "$img" ] || continue
        [ "$(noctalia msg wallpaper-get "$out" 2>/dev/null)" = "$img" ] && continue
        noctalia msg wallpaper-set "$out" "$img" >/dev/null
    done
}

if [ "${1:-}" = "--watch" ]; then
    # skwd-helm emits one JSON line per daemon event; re-sync on each (no-op if unchanged).
    # Reconnect if the skwd daemon is not up yet (login race) or restarts.
    while true; do
        sync_once
        skwd-helm watch 2>/dev/null | while read -r _; do sync_once; done
        sleep 5
    done
else
    sync_once
fi
