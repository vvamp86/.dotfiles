#!/usr/bin/env python3
"""palette + derive.yaml -> named colors -> ui roles -> apps."""
import sys
from pathlib import Path

import yaml

from oklch import mix, shade

ROOT = Path(__file__).parent
HUES = "red orange yellow green aqua blue purple".split()

# base00-base1F, in order
BASE = """background background_alt surface surface_selected text_muted text_soft text fg2
red orange yellow green aqua blue purple orange_dim
bg0 bg0 red_bright yellow_bright green_bright aqua_bright blue_bright purple_bright
orange_bright yellow_soft blue_soft blue_deep text_dim surface_alt border_subtle
background_selected""".split()


def read(path):
    return yaml.safe_load((ROOT / path).read_text())


def derive(palette, rules):
    named = palette.get("source", {})
    src = {k: named.get(v, v) for k, v in palette["colors"].items()}
    mode = rules[palette["variant"]]

    out = {name: mix(src["bg"], src["fg"], t) for name, t in mode["neutrals"].items()}
    for hue in HUES:
        out[hue] = src[hue]
        for variant, (lightness, chroma) in mode["variants"].items():
            out[f"{hue}_{variant}"] = shade(src[hue], lightness, chroma)

    out |= {name: out[fallback] for name, fallback in rules["extras"].items()}
    for name, value in palette.get("overrides", {}).items():
        if name not in out:
            raise ValueError(f"override of unknown color: {name}")
        out[name] = named.get(value, value)
    return out


def load_theme(path="theme.yaml", palette=None):
    theme = read(path)
    default = theme.pop("palette")
    palette = palette or default
    colors = derive(read(f"palettes/{palette}.yaml"), read("derive.yaml"))
    ui = theme["ui"]

    def look(name):
        while name in ui:
            name = ui[name]
        return colors[name]  # a typo raises KeyError with the bad name

    def walk(node):
        if isinstance(node, dict):
            return {k: walk(v) for k, v in node.items()}
        if isinstance(node, list):
            return [walk(v) for v in node]
        return look(node)

    return {"palette": palette, "colors": colors, **walk(theme),
            "base": {f"base{i:02X}": look(n) for i, n in enumerate(BASE)}}


if __name__ == "__main__":
    yaml.safe_dump(load_theme(palette=(sys.argv[1:] or [None])[0]),
                   sys.stdout, sort_keys=False)
