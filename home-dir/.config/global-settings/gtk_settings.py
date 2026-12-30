#!/usr/bin/env python3
"""Apply colors, theme, icons, font and light/dark preference to GTK.

Updates those keys in gtk-3.0 and gtk-4.0 settings.ini, makes each gtk.css
import the generated colors, then sets the same values with gsettings.
"""
import argparse
import os
import shutil
import subprocess
from pathlib import Path

from generate import MODES, load_appearance, read


def update_ini(path, values):
    """Set keys under [Settings], keeping every other line."""
    real = path.resolve()
    if str(real).startswith("/nix/store/"):
        print(f"skip   {path} (managed by home-manager)")
        return
    old = real.read_text(encoding="utf-8") if real.exists() else ""
    lines = old.splitlines() or ["[Settings]"]
    if "[Settings]" not in lines:
        lines.insert(0, "[Settings]")
    missing = dict(values)
    for i, line in enumerate(lines):
        key = line.split("=", 1)[0].strip()
        if key in values:
            lines[i] = f"{key}={values[key]}"
            missing.pop(key, None)
    at = lines.index("[Settings]") + 1
    lines[at:at] = [f"{key}={value}" for key, value in missing.items()]
    new = "\n".join(lines) + "\n"
    if new == old:
        return
    real.parent.mkdir(parents=True, exist_ok=True)
    backup = Path(f"{path}.orig")  # your file as it was before the first change
    if old and not backup.exists():
        shutil.copy2(real, backup)
        print(f"backup {backup}")
    real.write_text(new, encoding="utf-8")
    print(f"update {path}")


IMPORT = '@import "global.css";'


def ensure_import(path):
    """Make gtk.css load the generated colors."""
    real = path.resolve()
    if str(real).startswith("/nix/store/"):
        print(f"WARNING {path} is managed by home-manager; add the line there: {IMPORT}")
        return
    if path.is_symlink() and ({"themes", ".themes"} & set(real.parts) or not real.exists()):
        aside = Path(f"{path}.themelink")  # never edit a theme's own stylesheet
        path.rename(aside)
        print(f"moved  {path} (link into a theme) to {aside}")
        real = path
    old = real.read_text(encoding="utf-8") if real.exists() else ""
    if "@define-color" in old:
        print(f"WARNING {path} has its own @define-color lines, which may override the palette")
    if IMPORT in (line.strip() for line in old.splitlines()):
        return
    real.parent.mkdir(parents=True, exist_ok=True)
    backup = Path(f"{path}.orig")
    if old and not backup.exists():
        shutil.copy2(real, backup)
        print(f"backup {backup}")
    real.write_text(f"{IMPORT}\n{old}", encoding="utf-8")
    print(f"update {path}")


def theme_installed(name):
    home = Path.home()
    data = os.environ.get("XDG_DATA_DIRS") or "/usr/local/share:/usr/share"
    roots = [home / ".themes", home / ".local/share/themes", home / ".nix-profile/share/themes"]
    roots += [Path(d, "themes") for d in data.split(":") if d]
    return any((root / name).is_dir() for root in roots)


def main():
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("--mode", choices=MODES, help="default: theme.yaml")
    parser.add_argument("--palette", help="accepted for apply.sh; not used here")
    parser.add_argument("--no-gsettings", action="store_true", help="only edit the files")
    args = parser.parse_args()

    mode = args.mode or read("theme.yaml").get("mode", "dark")
    look = load_appearance(mode)
    font = look["font"]
    theme, icons = look["gtk_theme"], look["icons"]["theme"]
    name = f"{font['family']} {font['sizes'].get('gtk', font['size'])}"

    config = Path(os.environ.get("XDG_CONFIG_HOME") or Path.home() / ".config")
    for version in ("gtk-3.0", "gtk-4.0"):
        update_ini(config / version / "settings.ini", {
            "gtk-theme-name": theme,
            "gtk-icon-theme-name": icons,
            "gtk-font-name": name,
            "gtk-application-prefer-dark-theme": "1" if mode == "dark" else "0",
        })
        ensure_import(config / version / "gtk.css")

    if "GTK_THEME" in os.environ:
        print(f"WARNING GTK_THEME={os.environ['GTK_THEME']} is set; unset it or colors won't apply")
    if not theme_installed(theme):
        print(f"WARNING theme {theme} not found; install adw-gtk-theme")

    if args.no_gsettings or not shutil.which("gsettings"):
        return
    for key, value in (("gtk-theme", theme), ("icon-theme", icons), ("font-name", name),
                       ("color-scheme", f"prefer-{mode}")):
        result = subprocess.run(["gsettings", "set", "org.gnome.desktop.interface", key, value],
                                capture_output=True, text=True)
        if result.returncode:
            print(f"gsettings {key} failed: {result.stderr.strip()}")


if __name__ == "__main__":
    main()
