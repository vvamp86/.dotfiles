#!/usr/bin/env python3
"""Color comparison sheets (writes preview.html).

  preview.py                  color editor and palette grid for every theme
  preview.py A B              what changes between A and B
  preview.py --save NAME      snapshot the current theme to snapshots/NAME.json

A and B are PALETTE, PALETTE:light or a snapshot name such as "original".
"""
import json
import sys

from color import contrast, distance
from theme import META_KEYS, MODES, ROOT, flat, load_apps, load_theme, palette_names, read

SNAPSHOTS = ROOT / "snapshots"
WAYBAR = "waybar.workspaces."

# (text, background) settings to check for readability
PAIRS = [
    *((f"ui.{name}", "ui.background")
      for name in ("text", "text_muted", "text_dim", "error", "warning", "success")),
    ("rofi.foreground", "rofi.background"),
    ("rofi.selected_foreground", "rofi.selected_background"),
    (WAYBAR + "focused_foreground", WAYBAR + "focused_background"),
    (WAYBAR + "foreground", WAYBAR + "hover"),
    ("mako.text", "mako.background"),
    ("tmux.status_right.foreground", "tmux.status_right.background"),
    ("tmux.window_current.foreground", "tmux.window_current.background"),
]

STYLE = """body{font:13px monospace;margin:24px;background:#888;color:#000}
table{border-collapse:collapse;margin-bottom:12px}td,th{padding:5px 9px;text-align:left}
#picks{display:flex;flex-wrap:wrap;gap:8px;margin:12px 0}label{background:#ddd;padding:6px}
input[type=color]{vertical-align:middle;margin:0 4px}#mock span{display:inline-block;padding:4px 10px}"""


def settings(name):
    """Every app and ui setting as {key: hex}, from a snapshot or a theme."""
    snapshot = SNAPSHOTS / f"{name}.json"
    if snapshot.exists():
        return json.loads(snapshot.read_text())
    palette, _, mode = name.partition(":")
    theme = load_theme(palette=palette, mode=mode or "dark")
    return dict(flat({k: v for k, v in theme.items() if k not in META_KEYS}))


def cell(color, label=""):
    ink = max("#000000", "#ffffff", key=lambda c: contrast(color, c))
    return f'<td style="background:{color};color:{ink}">{label}<br>{color}</td>'


def table(rows):
    return "<table>" + "".join(f"<tr>{row}</tr>" for row in rows) + "</table>"


def palette_grid(name):
    palette, mode = name.split(":")
    colors = load_theme(palette=palette, mode=mode)["colors"]
    suffixes = ["", *(f"_{s}" for s in read("shades.yaml")[mode]["variants"])]
    hues = [k for k in colors if k + "_bright" in colors]
    neutrals = read("shades.yaml")[mode]["neutrals"]
    return (f"<h2>{name}</h2>"
            + table(["".join(cell(colors[k], k) for k in neutrals)])
            + table("".join(cell(colors[h + s], h + s) for s in suffixes) for h in hues))


def rating(ratio):
    return " ✗" if ratio < 3 else " ⚠" if ratio < 4.5 else ""


def readability(names):
    data = {n: settings(n) for n in names}

    def sample(values, fg, bg):
        ratio = contrast(values[fg], values[bg])
        return (f'<td style="color:{values[fg]};background:{values[bg]}">'
                f"Sample text {ratio:.1f}{rating(ratio)}</td>")

    rows = ["<th>" + "".join(f"<th>{n}" for n in names)]
    rows += [f"<th>{fg} on {bg.rsplit('.', 1)[-1]}" + "".join(sample(data[n], fg, bg) for n in names)
             for fg, bg in PAIRS]
    return ("<h2>Contrast: ⚠ below 4.5 (normal text), ✗ below 3 (large text, graphics)</h2>"
            + table(rows))


def diff(a, b):
    x, y = settings(a), settings(b)
    shared = x.keys() & y.keys()
    changed = sorted(((distance(x[k], y[k]), k) for k in shared if x[k].lower() != y[k].lower()),
                     reverse=True)
    for d, key in changed[:15]:  # terminal preview with truecolor swatches
        swatch = "".join("\x1b[48;2;{};{};{}m    \x1b[0m".format(*bytes.fromhex(v[key][1:]))
                         for v in (x, y))
        print(f"{d:.3f} {swatch} {key}")
    print(f"{len(changed)} of {len(shared)} settings differ ({a} -> {b})")
    for name, only in ((a, x.keys() - y.keys()), (b, y.keys() - x.keys())):
        if only:
            print(f"only in {name}:", ", ".join(sorted(only)))
    rows = [f"<th>setting<th>{a}<th>{b}<th>distance"]
    rows += [f"<th>{k}{cell(x[k])}{cell(y[k])}<td>{d:.3f}" for d, k in changed]
    return f"<h2>{a} → {b}</h2>" + table(rows)


def editor():
    """The interactive section: palettes and rules as data, plus preview.js."""
    settings, roles = read("settings.yaml"), read("roles.yaml")
    current = [settings["palette"], settings.get("mode", "dark")]
    theme = {"ui": roles["shared"], "ui_light": roles.get("light", {}),
             **{name: spec["colors"] for name, spec in load_apps().items()}}
    data = {"specs": {n: read(f"palettes/{n}.yaml") for n in palette_names()},
            "rules": read("shades.yaml"), "theme": theme, "pairs": PAIRS, "current": current}
    payload = json.dumps(data).replace("</", "<\\/")
    script = (ROOT / "lib" / "preview.js").read_text(encoding="utf-8")
    return f"""<h2>Adjust colors</h2>
<select id=theme></select> <select id=mode><option>dark<option>light</select>
<div id=picks></div><div id=mock></div><div id=contrast></div><div id=grid></div>
<p>Paste into <b id=file></b> to keep your changes: <button id=copy>copy</button></p>
<textarea id=out rows=20 cols=60 readonly></textarea>
<script>const DATA = {payload};
{script}</script><hr>"""


def save(name):
    if name in palette_names() or name == "original":
        sys.exit("pick a snapshot name that is not a palette name or 'original'")
    theme = load_theme()
    current = settings(f'{theme["palette"]}:{theme["mode"]}')
    SNAPSHOTS.mkdir(exist_ok=True)
    (SNAPSHOTS / f"{name}.json").write_text(json.dumps(current, indent=1))
    print(f"saved snapshots/{name}.json")


def main(args):
    if args[:1] == ["--save"] and len(args) == 2:
        return save(args[1])
    if not args:
        themes = [f"{n}:{m}" for n in palette_names() for m in MODES]
        body = editor() + readability(themes) + "".join(map(palette_grid, themes))
    elif len(args) == 2:
        body = diff(*args) + readability(args)
    else:
        sys.exit(__doc__)
    html = f"<!doctype html><meta charset=utf-8><style>{STYLE}</style>{body}"
    (ROOT / "preview.html").write_text(html, encoding="utf-8")
    print("wrote preview.html")


if __name__ == "__main__":
    main(sys.argv[1:])
