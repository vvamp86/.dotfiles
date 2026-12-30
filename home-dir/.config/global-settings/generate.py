#!/usr/bin/env python3
"""Resolve a theme: source colors -> named colors -> ui roles -> app settings.

  generate.py [PALETTE] [dark|light]    print the resolved theme as YAML
"""
import re
import sys
from pathlib import Path

import yaml

from oklch import mix, readable, set_lightness, shade

ROOT = Path(__file__).resolve().parent
MODES = ("dark", "light")
CORE_HUES = {"red", "green", "yellow", "blue", "purple"}
META_KEYS = ("palette", "mode", "colors", "base", "appearance")  # everything else is a setting

# base00-base1F, in order
BASE = """background background_alt surface surface_selected text_muted text_soft text fg2
red orange yellow green aqua blue purple orange_dim
bg0 bg0 red_bright yellow_bright green_bright aqua_bright blue_bright purple_bright
orange_bright yellow_soft blue_soft blue_deep text_dim surface_alt border_subtle
background_selected""".split()


def read(path):
    return yaml.safe_load((ROOT / path).read_text(encoding="utf-8"))


def palette_names():
    return sorted(path.stem for path in (ROOT / "palettes").glob("*.yaml"))


def flat(node, prefix=""):
    """Yield ("a.b.c", value) for every leaf of nested dicts and lists."""
    if isinstance(node, (dict, list)):
        items = node.items() if isinstance(node, dict) else enumerate(node)
        for key, value in items:
            yield from flat(value, f"{prefix}{key}.")
    else:
        yield prefix[:-1], node


def _check_hex(colors):
    for name, value in colors.items():
        if not re.fullmatch("#[0-9a-fA-F]{6}", str(value)):
            raise ValueError(f'{name} must be a quoted "#rrggbb" color, not {value!r}')


def _source_colors(spec, mode):
    """Return (background, foreground, {hue: hex}, ui changes) for one mode."""
    for section in ("dark", "colors"):
        if section not in spec:
            raise ValueError(f"palette has no {section!r} section")
    core, custom = spec["colors"], spec.get("custom") or {}
    if repeated := core.keys() & custom.keys():
        raise ValueError(f"custom colors repeat core names: {sorted(repeated)}")
    hues = core | custom
    if missing := CORE_HUES - hues.keys():
        raise ValueError(f"colors are missing: {sorted(missing)}")

    dark = spec["dark"]
    if missing := {"background", "foreground"} - dark.keys():
        raise ValueError(f"dark is missing: {sorted(missing)}")
    block = dict(spec.get(mode) or {})
    ui_changes = block.pop("ui", {})
    background = block.pop("background", None)
    foreground = block.pop("foreground", None)
    if mode == "light":  # anything not given is derived from the dark side
        background = background or set_lightness(dark["foreground"], 0.955)
        foreground = foreground or set_lightness(dark["background"], 0.33)

    _check_hex(hues | block | {"background": background, "foreground": foreground})
    if unknown := block.keys() - hues.keys():
        raise ValueError(f"unknown names under {mode}: {sorted(unknown)}")
    if mode == "light":
        hues = {name: block.get(name) or readable(value, background)
                for name, value in hues.items()}
    return background, foreground, hues | block, ui_changes


def _derive(background, foreground, hues, rules):
    """Build the neutral ramp and every hue's variants."""
    colors = {name: mix(background, foreground, t) for name, t in rules["neutrals"].items()}
    for hue, value in hues.items():
        shades = {hue: value.lower()} | {
            f"{hue}_{suffix}": shade(value, lightness, chroma)
            for suffix, (lightness, chroma) in rules["variants"].items()}
        if taken := colors.keys() & shades.keys():
            raise ValueError(f"color name used twice: {sorted(taken)}")
        colors |= shades
    return colors


def _resolver(colors, ui, theme_name):
    """Return a function that follows role names until it reaches a color."""
    def look(key, where, seen=()):
        if key in colors:
            return colors[key]
        if key in seen:
            raise ValueError(f"{where}: circular roles {' -> '.join((*seen, key))}")
        if key not in ui:
            raise ValueError(f"{where}: unknown color or role {key!r} in theme {theme_name}")
        return look(ui[key], where, (*seen, key))

    return look


def load_appearance(mode, path="appearance.yaml"):
    """Fonts and icons: plain values, never resolved as color names."""
    spec = read(path)
    try:
        font, icons = spec["font"], spec["icons"]
        return {"font": {"family": font["family"], "size": font["size"],
                         "sizes": font.get("sizes") or {}},
                "gtk_theme": spec["gtk_theme"][mode],
                "icons": {"directory": icons["directory"].rstrip("/"), "theme": icons[mode]}}
    except KeyError as missing:
        raise ValueError(f"{path} is missing {missing}") from None


def load_theme(path="theme.yaml", palette=None, mode=None):
    theme = read(path)
    default_palette, default_mode = theme.pop("palette"), theme.pop("mode", "dark")
    palette, mode = palette or default_palette, mode or default_mode
    if mode not in MODES:
        raise ValueError(f"mode must be one of {MODES}, not {mode!r}")

    background, foreground, hues, changes = _source_colors(read(f"palettes/{palette}.yaml"), mode)
    colors = _derive(background, foreground, hues, read("derive.yaml")[mode])

    light_ui = theme.pop("ui_light", {})
    ui = theme["ui"] = theme["ui"] | (light_ui if mode == "light" else {}) | changes
    if clash := colors.keys() & ui.keys():
        raise ValueError(f"names used as both a color and a ui role: {sorted(clash)}")
    look = _resolver(colors, ui, palette)

    def walk(node, where=""):
        if isinstance(node, dict):
            return {k: walk(v, f"{where}.{k}".lstrip(".")) for k, v in node.items()}
        if isinstance(node, list):
            return [walk(v, where) for v in node]
        return look(node, where)

    return {"palette": palette, "mode": mode, "colors": colors, **walk(theme),
            "appearance": load_appearance(mode),
            "base": {f"base{i:02X}": look(name, "base") for i, name in enumerate(BASE)}}


if __name__ == "__main__":
    args = sys.argv[1:] + [None, None]
    yaml.safe_dump(load_theme(palette=args[0], mode=args[1]), sys.stdout, sort_keys=False)
