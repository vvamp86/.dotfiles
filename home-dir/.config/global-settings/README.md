# colors

One palette file per theme, resolved into color fragments for each app.

    palettes/*.yaml -> generate.py (+ derive.yaml, theme.yaml) -> render.py -> generated/current/

Needs Python with PyYAML and Jinja2 (Arch: `python-yaml`, `python-jinja`).

## Use

    ./apply.sh                        # render, link into ~/.config, reload
    ./apply.sh catppuccin light       # choose palette and mode
    ./apply.sh --list                 # available palettes

The individual scripts:

    python3 render.py                                  # theme chosen in theme.yaml
    python3 render.py --palette catppuccin --mode light
    python3 compare.py                                 # editor and previews in compare.html
    python3 compare.py gruvbox gruvbox:light           # what differs
    python3 compare.py --save before                   # then: compare.py before gruvbox

## Fonts and icons

Set them in `appearance.yaml`, then run `./apply.sh`. Remove the matching font and icon
lines from your own app configs, or they may override the generated ones. tmux, btop and
flameshot get colors only. GTK apps (including the Waybar tray) follow your GTK icon theme.

## GTK settings

`apply.sh` runs `gtk_settings.py`, which sets the theme, icons, font and light/dark
preference from `appearance.yaml` in both `settings.ini` files and through `gsettings`.
Other keys, such as the cursor theme, are left as they are. It also adds
`@import "global.css";` to each `gtk.css`, and warns about `GTK_THEME` or a missing theme.

## Hook up the apps

Outputs are in `generated/current/APP/`. Link or copy each file to the path shown, then reference it.
`apply.sh` creates these links (backing up what was there); you add the lines in the last column once.

| App | File goes to | Then |
|---|---|---|
| alacritty | `~/.config/alacritty/global.toml` | under `[general]`: `import = ["~/.config/alacritty/global.toml"]` |
| btop | `~/.config/btop/themes/global.theme` | `color_theme = "global"` in `btop.conf` |
| flameshot | nowhere: no includes | copy the four keys into `flameshot.ini` under `[General]` |
| gtk 3 and 4 | `~/.config/gtk-{3.0,4.0}/global.css` | `@import "global.css";` in each `gtk.css`; GTK 3 also needs the `adw-gtk3` theme |
| qt 5 and 6 | `~/.config/qt{5,6}ct/colors/global.conf` | pick `global` in `qt5ct` / `qt6ct`; set `QT_QPA_PLATFORMTHEME=qt5ct` |
| vesktop | `~/.config/vesktop/themes/global.theme.css` | enable `global` once in Settings, Themes |
| neovim | `~/.config/nvim/lua/appearance/global.lua` | a colorscheme with no plugin; remove your old theme spec |
| obsidian (Minimal) | `<vault>/.obsidian/snippets/global.css` | list vaults in `appearance.yaml`; enable the `global` snippet |
| mako | `~/.config/mako/global.conf` | last line of `config`: `include=~/.config/mako/global.conf` |
| rofi | `~/.config/rofi/global.rasi` | `@import "global.rasi"` at the top of your theme (see `examples/theme.rasi`) |
| sway | `~/.config/sway/global.conf` | `include` it in `sway/config` above the `client.*` rules (see `examples/sway.config`) |
| swaylock | `~/.config/swaylock/global.conf` | lock with `lock.sh`; keep other options in your own `swaylock/config` (see `examples/`) |
| tmux | `~/.config/tmux/global.conf` | `source-file ~/.config/tmux/global.conf` |
| waybar | `~/.config/waybar/global.css` | `@import "global.css";` at the top of `style.css` |
| zathura | `~/.config/zathura/global` | `include global` in `zathurarc` |

## Edit

| To change            | Edit                |
|----------------------|---------------------|
| a theme's colors     | `palettes/NAME.yaml` |
| active theme or mode | `theme.yaml`        |
| what an app uses     | `theme.yaml`        |
| how shades are made  | `derive.yaml`       |
| output file format   | `templates/`        |

A new app needs a section in `theme.yaml`, a template, and a line in `APPS` in `render.py`.
`editor.js` repeats the math in `oklch.py` and `generate.py`; change them together.
