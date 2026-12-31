# global-settings

One palette file per theme, resolved into color, font and icon fragments for each app.

    palettes/*.yaml -> lib/theme.py (+ roles.yaml, shades.yaml) -> apps/*/ -> generated/current/

Needs Python with PyYAML and Jinja2 (Arch: `python-yaml`, `python-jinja`).

## Layout

    apply.sh        the one command you run
    settings.yaml   palette, mode, fonts, icons, GTK theme
    palettes/       source colors, one file per palette
    roles.yaml      shared color roles (background, accent, error, ...)
    shades.yaml     how neutrals and variants are derived
    apps/NAME/      app.yaml (colors, link, reload) and template.j2
    lib/            apply, theme, render, color math, GTK, preview
    tests/          python3 -m unittest discover tests

## Add a palette

Copy a file in `palettes/`. `colors` needs at least red, green, yellow, blue and purple;
any other name you add there gets the same variants.

## Use

    ./apply.sh                        # render, link into ~/.config, reload
    ./apply.sh catppuccin light       # choose palette and mode
    ./apply.sh --no-reload            # leave running apps alone
    ./apply.sh --list                 # available palettes

The individual tools:

    python3 lib/render.py                              # render only, no linking
    python3 lib/render.py --app sway --palette gruvbox
    python3 lib/preview.py                             # editor and previews in preview.html
    python3 lib/preview.py gruvbox gruvbox:light       # what differs
    python3 lib/preview.py --save before               # then: preview.py before gruvbox

## Fonts and icons

Set them in `settings.yaml`, then run `./apply.sh`. Remove the matching font and icon
lines from your own app configs, or they may override the generated ones. tmux, btop and
flameshot get colors only. GTK apps (including the Waybar tray) follow your GTK icon theme.

## GTK settings

`apply.sh` also sets the theme, icons, font and light/dark
preference from `settings.yaml` in both `settings.ini` files and through `gsettings`.
Other keys, such as the cursor theme, are left as they are. It also adds
`@import "global.css";` to each `gtk.css`, and warns about `GTK_THEME` or a missing theme.

## Hook up the apps

Outputs are in `generated/current/APP/`. `apply.sh` creates the links below (backing up what
was there); you add the lines in the last column once.

| App | Linked to | Then |
|---|---|---|
| alacritty | `~/.config/alacritty/global.toml` | under `[general]`: `import = ["~/.config/alacritty/global.toml"]` |
| btop | `~/.config/btop/themes/global.theme` | `color_theme = "global"` in `btop.conf` |
| flameshot | nowhere: no includes | copy the four keys into `flameshot.ini` under `[General]` |
| gtk 3 and 4 | `~/.config/gtk-{3.0,4.0}/global.css` | `gtk.css` import is added for you; GTK 3 also needs `adw-gtk3` |
| qt 5 and 6 | `~/.config/qt{5,6}ct/global.conf` | select that file as the color scheme in `qt5ct` / `qt6ct`; set `QT_QPA_PLATFORMTHEME=qt5ct` |
| vesktop | `~/.config/vesktop/themes/global.theme.css` | enable `global` once in Settings, Themes |
| neovim | `~/.config/nvim/lua/appearance/global.lua` | load it as a lazy.nvim spec (installs `gruvbox-material`); remove your old theme spec |
| obsidian (Minimal) | nowhere: manual | use `generated/current/obsidian/global.css` as you like |
| mako | `~/.config/mako/global.conf` | last line of `config`: `include=~/.config/mako/global.conf` |
| rofi | `~/.config/rofi/global.rasi` | `@import "global.rasi"` at the top of your theme |
| sway | `~/.config/sway/config.d/global.conf` | `include` it in `sway/config` above the `client.*` rules |
| swaylock | `~/.config/swaylock/global.conf` | `swaylock -C ~/.config/swaylock/global.conf` |
| tmux | `~/.config/tmux/config.d/global.conf` | `source-file ~/.config/tmux/config.d/global.conf` |
| waybar | `~/.config/waybar/global.css` | `@import "global.css";` at the top of `style.css` |
| zathura | `~/.config/zathura/global` | `include global` in `zathurarc` |

## Edit

| To change              | Edit                        |
|------------------------|-----------------------------|
| a theme's colors       | `palettes/NAME.yaml`        |
| palette, mode, fonts, icons | `settings.yaml`        |
| a role shared by apps  | `roles.yaml`                |
| what one app uses      | `apps/NAME/app.yaml`        |
| output file format     | `apps/NAME/template.j2`     |
| how shades are made    | `shades.yaml`               |

## Add an app

Make `apps/NAME/` with two files; nothing else needs editing.

    # apps/NAME/app.yaml
    output: global.conf            # written to generated/current/NAME/
    link: [NAME/global.conf]       # under ~/.config; [] to link nothing
    reload: {command: [NAMEctl, reload]}     # optional
    colors:                        # role or color names, never hex
      background: background
      text: text

    # apps/NAME/template.j2
    background={{ app.background }}
    foreground={{ app.text }}

`lib/preview.js` repeats the math in `lib/color.py` and `lib/theme.py`; change them together
(a test checks that they agree when `node` is installed).
