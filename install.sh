#!/usr/bin/env bash
# Deploy configs from this repo onto the system (copies, not symlinks).
# Existing files are backed up to ~/.dotfiles-backup/<timestamp>/ first.
# Usage: ./install.sh [--dry-run]
#   system/ (greetd) is NOT installed automatically — copy it with sudo by hand.
set -euo pipefail
REPO="$(cd "$(dirname "$0")" && pwd)"
BACKUP="$HOME/.dotfiles-backup/$(date +%Y%m%d-%H%M%S)"
DRY=""; [ "${1:-}" = "--dry-run" ] && DRY="--dry-run"

deploy() {  # deploy <repo-subdir> <target-dir>
  local src="$REPO/$1" dst="$2"
  [ -d "$src" ] || return 0
  echo "==> $1  ->  $dst"
  mkdir -p "$dst"
  rsync -a $DRY --itemize-changes --backup --backup-dir="$BACKUP/${1}" "$src/" "$dst/"
}

deploy config "$HOME/.config"
deploy home   "$HOME"
deploy bin    "$HOME/.local/bin"
deploy state  "$HOME/.local/state"

# Zen profile chrome lives inside the profile dir, not ~/.config/zen/chrome
if [ -z "$DRY" ] && [ -d "$HOME/.config/zen/chrome" ]; then
  prof=$(grep -m1 '^Default=' "$HOME/.config/zen/installs.ini" 2>/dev/null | cut -d= -f2- || true)
  if [ -n "$prof" ]; then
    rsync -a "$HOME/.config/zen/chrome/" "$HOME/.config/zen/$prof/chrome/"
    rm -rf "$HOME/.config/zen/chrome"
  fi
fi

echo "done. backups (if any): $BACKUP"
