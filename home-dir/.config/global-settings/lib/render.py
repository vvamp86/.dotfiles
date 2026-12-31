#!/usr/bin/env python3
"""Render each app's template into generated/current/NAME/.

Templates in apps/NAME/template.j2 receive:
  theme    palette name and mode
  app      this app's resolved colors
  font, font_size, icons   from settings.yaml

The "rgba" filter adds transparency: {{ color | rgba(0.5) }}.
"""
import argparse
import colorsys
import sys
from pathlib import Path

import yaml
from jinja2 import Environment, FileSystemLoader, StrictUndefined, TemplateError

from color import mix
from theme import APPS_DIR, MODES, OUTPUT_DIR, load_apps, load_theme

ERRORS = (OSError, ValueError, yaml.YAMLError, TemplateError)


def rgba(color, alpha):
    """"#rrggbb" -> "rgba(r,g,b,alpha)", for apps that reject 8-digit hex."""
    r, g, b = bytes.fromhex(color[1:])
    return f"rgba({r},{g},{b},{alpha})"


def rgb(color):
    """'#rrggbb' as 'r, g, b'."""
    return ", ".join(str(int(color[i:i + 2], 16)) for i in (1, 3, 5))


def hsl(color):
    """'#rrggbb' as (hue in degrees, saturation %, lightness %)."""
    h, l, s = colorsys.rgb_to_hls(*(int(color[i:i + 2], 16) / 255 for i in (1, 3, 5)))
    return round(h * 360), round(s * 100), round(l * 100)


def render(theme, apps, names):
    """Return {relative output path: text}. Nothing is written here."""
    env = Environment(loader=FileSystemLoader(APPS_DIR), undefined=StrictUndefined,
                      trim_blocks=True, lstrip_blocks=True, keep_trailing_newline=True)
    env.filters.update(rgba=rgba, mix=mix, rgb=rgb, hsl=hsl)
    font = theme["appearance"]["font"]
    outputs = {}
    for name in names:
        outputs[Path(name, apps[name]["output"])] = env.get_template(f"{name}/template.j2").render(
            theme={"palette": theme["palette"], "mode": theme["mode"]}, app=theme[name],
            font=font["family"], font_size=font["sizes"].get(name, font["size"]),
            icons=theme["appearance"]["icons"])
    return outputs


def build(palette=None, mode=None, names=None, output_dir=OUTPUT_DIR):
    """Resolve, render and write. Return (theme, apps)."""
    apps = load_apps()
    if unknown := set(names or ()) - apps.keys():
        raise ValueError(f"unknown apps: {sorted(unknown)}")
    theme = load_theme(palette, mode, apps)
    outputs = render(theme, apps, names or apps)  # all must succeed before any write
    for relative, text in outputs.items():
        target = output_dir / relative
        target.parent.mkdir(parents=True, exist_ok=True)
        target.write_text(text, encoding="utf-8")
    print(f"Theme: {theme['palette']} ({theme['mode']})")
    for relative in outputs:
        print(f"  {relative}")
    return theme, apps


def main():
    parser = argparse.ArgumentParser(description="Generate application theme fragments.")
    parser.add_argument("--palette", help="file name in palettes/ (default: settings.yaml)")
    parser.add_argument("--mode", choices=MODES, help="default: settings.yaml")
    parser.add_argument("--app", action="append",
                        help="render only this app; repeatable (default: all)")
    parser.add_argument("--output-dir", type=Path, default=OUTPUT_DIR)
    parser.add_argument("--list-apps", action="store_true", help="list apps and exit")
    args = parser.parse_args()

    try:
        if args.list_apps:
            print("\n".join(load_apps()))
        else:
            build(args.palette, args.mode, args.app, args.output_dir)
    except ERRORS as error:
        print(f"theme generation failed: {type(error).__name__}: {error}", file=sys.stderr)
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main())
