#!/bin/sh
# Noctalia post_hook: copy the normal border colors (rendered by the
# umbriel_scratchpad_border template) into the scratchpad rule at the end of
# ~/.config/umbriel/config.toml, which must stay there to beat noctalia.toml.
C="${XDG_CACHE_HOME:-$HOME/.cache}/noctalia/umbriel-scratchpad-border.txt"
F="${XDG_CONFIG_HOME:-$HOME/.config}/umbriel/config.toml"
focused=$(sed -n 1p "$C"); unfocused=$(sed -n 2p "$C")
case "$focused$unfocused" in *'#'*'#'*) ;; *) exit 0 ;; esac
sed -i -E "/^match\.is_scratchpad = true$/,/^border_color_unfocused/{
s|^border_color_focused = \".*\"|border_color_focused = \"$focused\"|
s|^border_color_unfocused = \".*\"|border_color_unfocused = \"$unfocused\"|
}" "$F"
