#!/usr/bin/env python3
"""Render one color fragment per application into generated/current/.

Templates in templates/ receive:
  theme   the complete resolved theme
  colors  generated colors
  ui      resolved UI roles
  app     resolved settings for this application
  font, font_size, icons   from appearance.yaml

The "rgba" filter adds transparency: {{ color | rgba(0.5) }}.
"""
import argparse
import sys
from pathlib import Path

import yaml
from jinja2 import Environment, FileSystemLoader, StrictUndefined, TemplateError

from generate import MODES, ROOT, load_theme

# app: (template, output file)
APPS = {
    "alacritty": ("alacritty.toml.j2", "global.toml"),
    "btop": ("btop.theme.j2", "global.theme"),
    "flameshot": ("flameshot.ini.j2", "global.ini"),
    "gtk": ("gtk.css.j2", "global.css"),
    "mako": ("mako.conf.j2", "global.conf"),
    "qt": ("qt.conf.j2", "global.conf"),
    "rofi": ("rofi.rasi.j2", "global.rasi"),
    "sway": ("sway.conf.j2", "global.conf"),
    "swaylock": ("swaylock.conf.j2", "global.conf"),
    "tmux": ("tmux.conf.j2", "global.conf"),
    "waybar": ("waybar.css.j2", "global.css"),
    "zathura": ("zathura.conf.j2", "global"),
}


def rgba(color, alpha):
    """"#rrggbb" -> "rgba(r,g,b,alpha)", for apps that reject 8-digit hex."""
    r, g, b = bytes.fromhex(color[1:])
    return f"rgba({r},{g},{b},{alpha})"


def render(theme, apps):
    """Return {relative output path: text}. Nothing is written here."""
    env = Environment(loader=FileSystemLoader(ROOT / "templates"), undefined=StrictUndefined,
                      trim_blocks=True, lstrip_blocks=True, keep_trailing_newline=True)
    env.filters["rgba"] = rgba
    outputs = {}
    for app in apps:
        if app not in theme:
            raise ValueError(f"theme.yaml has no {app!r} section")
        template, filename = APPS[app]
        font = theme["appearance"]["font"]
        outputs[Path(app, filename)] = env.get_template(template).render(
            theme=theme, colors=theme["colors"], ui=theme["ui"], app=theme[app],
            font=font["family"], font_size=font["sizes"].get(app, font["size"]),
            icons=theme["appearance"]["icons"])
    return outputs


def main():
    parser = argparse.ArgumentParser(description="Generate application theme fragments.")
    parser.add_argument("--palette", help="file name in palettes/ (default: theme.yaml)")
    parser.add_argument("--mode", choices=MODES, help="default: theme.yaml")
    parser.add_argument("--app", choices=APPS, action="append",
                        help="render only this app; repeatable (default: all)")
    parser.add_argument("--output-dir", type=Path, default=ROOT / "generated" / "current")
    parser.add_argument("--list-apps", action="store_true", help="list apps and exit")
    args = parser.parse_args()

    if args.list_apps:
        print("\n".join(APPS))
        return 0

    try:
        theme = load_theme(palette=args.palette, mode=args.mode)
        outputs = render(theme, args.app or APPS)  # all must succeed before any write
        for relative, text in outputs.items():
            target = args.output_dir / relative
            target.parent.mkdir(parents=True, exist_ok=True)
            target.write_text(text, encoding="utf-8")
    except (OSError, ValueError, yaml.YAMLError, TemplateError) as error:
        print(f"theme generation failed: {type(error).__name__}: {error}", file=sys.stderr)
        return 1

    print(f"Theme: {theme['palette']} ({theme['mode']})")
    for relative in outputs:
        print(f"  {relative}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
