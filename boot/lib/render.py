#!/usr/bin/env python3
"""Usage: render.py GLOBAL_CONF OUTDIR -- render every modules/*/*.j2."""
import os, pwd, re, shlex, sys
from pathlib import Path
import jinja2

ROOT = Path(__file__).resolve().parent.parent
# boot's short names -> GTK named colors
COLORS = {"bg": "window_bg_color", "surface": "card_bg_color", "fg": "window_fg_color",
          "accent": "accent_bg_color", "error": "error_color"}

def load_conf(path):
    out = {}
    for line in path.read_text().splitlines():
        m = re.match(r"\s*([A-Za-z_]\w*)\s*[=:](.*)", line)
        if m:
            # '#' followed by a space (or nothing) is a comment
            val = re.split(r"(?:^|\s)#(?=\s|$)", m[2].strip())[0]
            out[m[1].lower()] = val.strip().strip("\"'")
    return out

def expand(location, base):
    """~ means the home of whoever ran sudo, not /root."""
    if location == "~" or location.startswith("~/"):
        user = os.environ.get("SUDO_USER")
        home = pwd.getpwnam(user).pw_dir if user else str(Path.home())
        location = home + location[1:]
    return (base / location).resolve()

def read_gtk(folder):
    """Font, theme and colors as GTK itself would see them."""
    ini = folder / "settings.ini"
    if not ini.is_file():
        sys.exit(f"gtk_config: {ini} not found (run global-settings/apply.sh)")
    settings = dict(re.findall(r"^\s*(gtk-[\w-]+)\s*=\s*(.*?)\s*$", ini.read_text(), re.M))
    font = re.fullmatch(r"(.+?),?\s+(\d+)", settings.get("gtk-font-name", ""))
    if not font:
        sys.exit(f"{ini}: needs gtk-font-name=FAMILY SIZE")
    defined = {}
    # gtk.css comes second: its own definitions win over what it imports
    for name in ("global.css", "gtk.css"):
        if (folder / name).is_file():
            defined.update(re.findall(
                r"@define-color\s+(\w+)\s+#([0-9a-fA-F]{6})\s*;", (folder / name).read_text()))
    if missing := [g for g in COLORS.values() if g not in defined]:
        sys.exit(f"{folder}: no @define-color for {', '.join(missing)}")
    return {"font": font[1], "font_size": int(font[2]),
            "gtk_theme": settings.get("gtk-theme-name", ""), "gtk_dir": str(folder),
            } | {short: "#" + defined[g].lower() for short, g in COLORS.items()}

def build_context(conf):
    cfg = load_conf(ROOT / "global.default.conf")
    cfg.update(load_conf(conf))
    # --gtk-config (via the environment) beats the line in global.conf
    location = os.environ.get("GTK_CONFIG") or cfg["gtk_config"] or "~/.config/gtk-3.0"
    cfg.update(read_gtk(expand(location, conf.parent)))
    for role in COLORS:
        cfg[role + "_rgb"] = [round(int(cfg[role][i:i + 2], 16) / 255, 4) for i in (1, 3, 5)]
    for key in ("keep_8h", "keep_weekly", "keep_monthly"):
        if not cfg[key].isdigit() or int(cfg[key]) < 1:
            sys.exit(f"{key} must be a whole number of at least 1, got {cfg[key]!r}")
    cfg["font_px"] = round(cfg["font_size"] * 96 / 72 * float(cfg["boot_scale"]))
    return cfg

def main(conf, outdir):
    cfg = build_context(Path(conf).resolve())
    env = jinja2.Environment(loader=jinja2.FileSystemLoader(ROOT / "modules"),
                             undefined=jinja2.StrictUndefined, keep_trailing_newline=True,
                             trim_blocks=True)
    for src in sorted((ROOT / "modules").glob("*/*.j2")):
        name = src.relative_to(ROOT / "modules").as_posix()
        dest = Path(outdir) / name[:-3]
        dest.parent.mkdir(parents=True, exist_ok=True)
        dest.write_text(env.get_template(name).render(cfg))
    # shell variables for the module scripts
    Path(outdir, "env").write_text("".join(
        f"CFG_{k}={shlex.quote(str(cfg[k]))}\n"
        for k in ("font", "font_px", "wallpaper", "fg", "accent", "gtk_theme", "gtk_dir")))

if __name__ == "__main__":
    main(*sys.argv[1:3])
