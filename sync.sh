#!/usr/bin/env bash
# Pull current configs from the system into this repo.
# Usage: ./sync.sh            — copy everything listed below into the repo
set -euo pipefail
REPO="$(cd "$(dirname "$0")" && pwd)"
C="$HOME/.config"

EXCLUDES=(
  --exclude='*.bak' --exclude='*.bak-*' --exclude='*.bak.*' --exclude='*.save'
  --exclude='.git/' --exclude='Logs/' --exclude='*.log*'
)

# "source  ->  destination inside repo"
copy() {  # copy <src> <dst> [extra rsync args...]
  local src="$1" dst="$2"; shift 2
  [ -e "$src" ] || { echo "skip (missing): $src"; return; }
  mkdir -p "$(dirname "$REPO/$dst")"
  if [ -d "$src" ]; then
    mkdir -p "$REPO/$dst"
    rsync -a --delete "${EXCLUDES[@]}" "$@" "$src/" "$REPO/$dst/"
  else
    rsync -a "$src" "$REPO/$dst"
  fi
}

# --- Desktop: compositor / shell ---
copy "$C/umbriel"              config/umbriel
copy "$C/niri"                 config/niri
copy "$C/noctalia"             config/noctalia --exclude='plugins/'   # plugins are downloaded, list is in plugins.json
copy "$HOME/.local/state/noctalia/settings.toml" state/noctalia/settings.toml
copy "$C/xdg-desktop-portal"   config/xdg-desktop-portal
copy "$C/skwd-wall-v2"         config/skwd-wall-v2
copy /etc/greetd/config.toml   system/etc/greetd/config.toml

# --- Editor / terminal / shell ---
copy "$C/nvim"                 config/nvim
copy "$C/fastfetch"            config/fastfetch
copy "$C/kitty"                config/kitty
copy "$C/alacritty"            config/alacritty
copy "$C/fish/config.fish"     config/fish/config.fish
copy "$C/fish/fish_plugins"    config/fish/fish_plugins
copy "$C/micro/settings.json"  config/micro/settings.json
copy "$C/micro/bindings.json"  config/micro/bindings.json
copy "$C/yazi"                 config/yazi
copy "$C/btop"                 config/btop
copy "$C/cava"                 config/cava
copy "$HOME/.bashrc"           home/.bashrc
copy "$HOME/.zshrc"            home/.zshrc

# --- Theming ---
copy "$C/gtk-3.0"              config/gtk-3.0 --exclude='bookmarks'
copy "$C/gtk-4.0"              config/gtk-4.0
copy "$C/qt5ct"                config/qt5ct
copy "$C/qt6ct"                config/qt6ct
copy "$C/luciole"              config/luciole
copy "$C/Vencord/themes"       config/Vencord/themes
copy "$C/Vencord/settings/quickCss.css" config/Vencord/settings/quickCss.css
copy "$C/zen/dz8olbka.Default (release)/chrome" config/zen/chrome
copy "$C/spicetify/config-xpui.ini" config/spicetify/config-xpui.ini

# --- Apps / hardware ---
copy "$C/mpv"                  config/mpv
copy "$C/spotify-flags.conf"   config/spotify-flags.conf
copy "$C/mimeapps.list"        config/mimeapps.list
copy "$C/pipewire"             config/pipewire
copy "$C/wireplumber"          config/wireplumber
copy "$C/OpenTabletDriver/settings.json" config/OpenTabletDriver/settings.json
copy "$C/fancontrol"           config/fancontrol
copy "$C/lact"                 config/lact

# --- Own scripts ---
for f in install-fast-fans osu-wine osu-wine-lowlatency osu-lazer-lowlatency; do
  copy "$HOME/.local/bin/$f" "bin/$f"
done

# --- Sanitize personal data (repo is public) ---
python3 - "$REPO" <<'PY'
import json, re, sys, pathlib
r = pathlib.Path(sys.argv[1])
j = r / "config/noctalia/settings.json"
if j.exists():
    d = json.loads(j.read_text())
    if "location" in d: d["location"]["name"] = ""
    j.write_text(json.dumps(d, indent=4, ensure_ascii=False) + "\n")
t = r / "state/noctalia/settings.toml"
if t.exists():
    t.write_text(re.sub(r'(?m)^(\s*address\s*=\s*)".*"', r'\1""', t.read_text()))
PY

echo "done. review with: git -C \"$REPO\" status"
