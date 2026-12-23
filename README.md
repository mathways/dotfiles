# dotfiles — Umbriel

Конфиги рабочего стола **CachyOS + Umbriel + Noctalia v5** (AMD RX 7800 XT).

## Структура

```
config/          → ~/.config
  umbriel/         композитор: config.toml + cfg/*.toml, scripts/, effects/popin
  niri/            старый композитор (запасная сессия)
  noctalia/        шелл Noctalia: settings, templates.toml, templates/, colorschemes
                   (plugins/ не храним — список в plugins.json)
  nvim/            NvChad + matugen/base16
  fastfetch/       config.jsonc, логотипы, themes/
  kitty/ alacritty/ fish/ micro/ yazi/ btop/ cava/
  gtk-3.0/ gtk-4.0/ qt5ct/ qt6ct/   темы (генерируются Noctalia)
  luciole/         файловый менеджер Noctalia
  Vencord/         темы Discord (noctalia-glass и др.) + quickCss
  zen/chrome/      userChrome.css + zen-themes для активного профиля Zen
  spicetify/ mpv/ pipewire/ wireplumber/ OpenTabletDriver/ fancontrol/ lact/
  skwd-wall-v2/    обои + matugen-шаблоны
  xdg-desktop-portal/ mimeapps.list spotify-flags.conf
state/noctalia/  → ~/.local/state/noctalia (settings.toml: builtin-шаблоны)
home/            → ~  (.bashrc, .zshrc)
bin/             → ~/.local/bin (свои скрипты: osu-wine*, install-fast-fans)
system/          → /  (greetd; ставить вручную через sudo)
```

## Использование

```sh
./sync.sh              # забрать текущие конфиги с системы в репо
git add -A && git commit -m "sync" && git push

./install.sh --dry-run # посмотреть, что изменится
./install.sh           # разложить конфиги (старые файлы → ~/.dotfiles-backup/<дата>)
```

Что именно синхронизируется — список в `sync.sh`; чтобы добавить новый конфиг, допиши строку `copy ...`.

## Заметки

- Проверка Umbriel: `umbriel config validate` (warnings тоже считаются ошибкой).
- Цвета umbriel/kitty/gtk/etc. генерирует Noctalia — файлы `noctalia.*` перезапишутся при смене обоев.
- Spicetify после обновления Spotify: `spicetify update && spicetify backup apply`.
- fish-плагины ставятся через fisher: `fisher update` (список в `fish_plugins`).
- `sync.sh` вычищает из конфигов Noctalia город погоды (`location.name`, `address`) — локально там autoLocate.
