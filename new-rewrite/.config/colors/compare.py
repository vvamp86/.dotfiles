#!/usr/bin/env python3
"""Color comparison sheets (writes compare.html).

  compare.py                          palette grid for every theme
  compare.py A B                      what changes between A and B
  compare.py --save before            snapshot the current theme to before.json

A and B are a palette name, "original" (baseline.json) or a saved snapshot name.
"""
import json
import sys

from generate import HUES, ROOT, load_theme
from oklch import distance

# (text, background) settings to check for readability
PAIRS = [("ui.text", "ui.background"), ("ui.text_muted", "ui.background"),
         ("ui.text_dim", "ui.background"), ("ui.error", "ui.background"),
         ("ui.warning", "ui.background"), ("ui.success", "ui.background"),
         ("rofi.foreground", "rofi.background"),
         ("rofi.selected_foreground", "rofi.selected_background"),
         ("waybar.workspaces.focused_foreground", "waybar.workspaces.focused_background"),
         ("mako.text", "mako.background")]


def flat(x, p=""):
    if isinstance(x, (dict, list)):
        for k, v in (x.items() if isinstance(x, dict) else enumerate(x)):
            yield from flat(v, f"{p}{k}.")
    else:
        yield p[:-1], x


def settings(name):
    """Every app and ui setting as {key: hex}."""
    path = ROOT / f"{name}.json"
    if name == "original":
        path = ROOT / "baseline.json"
    if path.exists():
        return json.loads(path.read_text())
    theme = load_theme(palette=name)
    return dict(flat({k: v for k, v in theme.items() if k not in ("palette", "colors", "base")}))


def contrast(a, b):
    """WCAG contrast ratio, 1 to 21. Aim for 4.5 for normal text."""
    def lum(h):
        r, g, b = (int(h[i:i + 2], 16) / 255 for i in (1, 3, 5))
        r, g, b = (u / 12.92 if u <= 0.04045 else ((u + 0.055) / 1.055) ** 2.4 for u in (r, g, b))
        return 0.2126 * r + 0.7152 * g + 0.0722 * b
    hi, lo = sorted((lum(a), lum(b)), reverse=True)
    return (hi + 0.05) / (lo + 0.05)


def cell(color, label=""):
    ink = "#000" if contrast(color, "#000000") > contrast(color, "#ffffff") else "#fff"
    return f'<td style="background:{color};color:{ink}">{label}<br>{color}</td>'


def palette_grid(name):
    colors = load_theme(palette=name)["colors"]
    variants = ["", "_bright", "_soft", "_dim", "_deep"]
    rows = "".join("<tr>" + "".join(cell(colors[h + v], h + v) for v in variants) + "</tr>" for h in HUES)
    neutrals = "".join(cell(v, k) for k, v in colors.items() if k.startswith(("bg", "gray", "fg")))
    extras = "".join(cell(colors[k], k) for k in ("teal",) if k in colors)
    return f"<h2>{name}</h2><table><tr>{neutrals}</tr></table><table>{rows}<tr>{extras}</tr></table>"


def readability(names):
    data = {n: settings(n) for n in names}
    head = "".join(f"<th>{n}" for n in names)
    rows = ""
    for fg, bg in PAIRS:
        rows += f"<tr><th>{fg} on {bg.rsplit('.', 1)[-1]}"
        for n in names:
            f, b = data[n][fg], data[n][bg]
            ratio = contrast(f, b)
            rows += f'<td style="color:{f};background:{b}">Sample text {ratio:.1f}{" ⚠" if ratio < 3 else ""}</td>'
        rows += "</tr>"
    return f"<h2>Readability (contrast ratio, ⚠ below 3)</h2><table><tr><th>{head}{rows}</table>"


def diff(a, b):
    x, y = settings(a), settings(b)
    changed = sorted(((distance(x[k], y[k]), k) for k in x.keys() & y.keys()
                      if x[k].lower() != y[k].lower()), reverse=True)
    for d, k in changed[:15]:  # terminal preview with truecolor swatches
        swatch = "".join("\x1b[48;2;{};{};{}m    \x1b[0m".format(*bytes.fromhex(c[k][1:])) for c in (x, y))
        print(f"{d:.3f} {swatch} {k}")
    print(f"{len(changed)} of {len(x.keys() & y.keys())} settings differ ({a} -> {b})")
    for label, keys in ((f"only in {a}", x.keys() - y.keys()), (f"only in {b}", y.keys() - x.keys())):
        if keys:
            print(label + ":", ", ".join(sorted(keys)))
    rows = "".join(f"<tr><th>{k}{cell(x[k])}{cell(y[k])}<td>{d:.3f}" for d, k in changed)
    return f"<h2>{a} → {b}</h2><table><tr><th>setting<th>{a}<th>{b}<th>distance{rows}</table>"


def main(args):
    themes = sorted(p.stem for p in (ROOT / "palettes").glob("*.yaml"))
    if args[:1] == ["--save"] and len(args) == 2:
        if args[1] in themes + ["original", "baseline"]:
            sys.exit("pick a snapshot name that is not a theme name")
        current = settings(load_theme()["palette"])
        (ROOT / f"{args[1]}.json").write_text(json.dumps(current, indent=1))
        return print(f"saved {args[1]}.json")
    if not args:
        body = readability(themes) + "".join(map(palette_grid, themes))
    elif len(args) == 2:
        body = diff(*args) + readability(args)
    else:
        sys.exit(__doc__)
    style = ("body{font:13px monospace;margin:24px;background:#888;color:#000}"
             "table{border-collapse:collapse;margin-bottom:12px}td,th{padding:5px 9px;text-align:left}")
    (ROOT / "compare.html").write_text(f"<!doctype html><meta charset=utf-8><style>{style}</style>{body}")
    print("wrote compare.html")


if __name__ == "__main__":
    main(sys.argv[1:])
