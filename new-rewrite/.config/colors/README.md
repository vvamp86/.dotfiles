# colors

One palette file per theme, resolved into color fragments for each app.

    palettes/*.yaml -> generate.py (+ derive.yaml, theme.yaml) -> render.py -> generated/current/

Needs Python with PyYAML and Jinja2 (Arch: `python-yaml`, `python-jinja`).

## Use

    python3 render.py                                  # theme chosen in theme.yaml
    python3 render.py --palette catppuccin --mode light
    python3 compare.py                                 # editor and previews in compare.html
    python3 compare.py gruvbox gruvbox:light           # what differs
    python3 compare.py --save before                   # then: compare.py before gruvbox

## Hook up the apps

Outputs are in `generated/current/APP/`. Link or copy each file to the path shown, then reference it.
`render.py` never writes into `~/.config` itself.

| App | File goes to | Then |
|---|---|---|
| alacritty | `~/.config/alacritty/colors.toml` | under `[general]`: `import = ["~/.config/alacritty/colors.toml"]` |
| btop | `~/.config/btop/themes/colors.theme` | `color_theme = "colors"` in `btop.conf` |
| flameshot | nowhere: no includes | copy the four keys into `flameshot.ini` under `[General]` |
| mako | `~/.config/mako/colors.conf` | last line of `config`: `include=~/.config/mako/colors.conf` |
| rofi | `~/.config/rofi/colors.rasi` | `@import "colors.rasi"`, then use `@foreground`, `@border-col` and so on |
| swaylock | `~/.config/swaylock/config` | it is the whole config: add non-color options to the template |
| tmux | `~/.config/tmux/colors.conf` | `source-file ~/.config/tmux/colors.conf` |
| waybar | `~/.config/waybar/colors.css` | `@import "colors.css";` at the top of `style.css` |
| zathura | `~/.config/zathura/colors` | `include colors` in `zathurarc` |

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
