#!/usr/bin/env python3
"""Render a theme, link the generated files into ~/.config and reload running apps."""
import argparse
import os
import shutil
import subprocess
import sys
import time
from pathlib import Path

import gtk
import preview
from render import ERRORS, build
from theme import MODES, OUTPUT_DIR, palette_names


def link(source, target):
    """Point target at source, keeping a backup of whatever was there."""
    if target.is_symlink():
        if os.readlink(target) == str(source):
            return
        if str(target.resolve()).startswith("/nix/store/"):
            print(f"skip   {target} (managed by home-manager; remove it there first)")
            return
    target.parent.mkdir(parents=True, exist_ok=True)
    if os.path.lexists(target):
        backup = target.with_name(f"{target.name}.bak.{time.strftime('%Y%m%d-%H%M%S')}")
        target.rename(backup)
        print(f"backup {backup}")
    target.symlink_to(source)
    print(f"link   {target}")


def quiet(command):
    """Run a command silently; return None if it is not installed."""
    if not shutil.which(command[0]):
        return None
    return subprocess.run(command, capture_output=True, text=True)


def reload(name, spec, config):
    """Skipped when the app is not installed or not running."""
    hook = spec.get("reload")
    if not hook:
        return
    target = str(config / spec["link"][0]) if spec["link"] else ""
    check = hook.get("check")
    if check and getattr(quiet(check), "returncode", 1) != 0:
        return
    result = quiet([part.replace("{target}", target) for part in hook["command"]])
    if check and result and result.returncode:
        print(f"{name} did not reload: {result.stderr.strip()}", file=sys.stderr)


def main():
    parser = argparse.ArgumentParser(prog="apply.sh", description=__doc__)
    parser.add_argument("choices", nargs="*", metavar="PALETTE | dark | light",
                        help="default: the values in settings.yaml")
    parser.add_argument("--preview", action="store_true", help="also write preview.html")
    parser.add_argument("--no-reload", action="store_true", help="do not reload running apps")
    parser.add_argument("--list", action="store_true", help="list palettes")
    args = parser.parse_intermixed_args()

    if args.list:
        print("\n".join(palette_names()))
        return 0

    palette = mode = None
    for choice in args.choices:
        if choice in MODES:
            mode = choice
        else:
            palette = choice

    try:
        theme, apps = build(palette, mode)  # nothing is linked if this fails
        config = Path(os.environ.get("XDG_CONFIG_HOME") or Path.home() / ".config")
        for name, spec in apps.items():
            for destination in spec["link"]:
                link(OUTPUT_DIR / name / spec["output"], config / destination)
        gtk.apply(config, theme["mode"], theme["appearance"],
                           gsettings=not args.no_reload)
        if args.preview:
            preview.main([])
        if not args.no_reload:
            for name, spec in apps.items():
                reload(name, spec, config)
        for name, spec in apps.items():
            if "note" in spec:
                output = OUTPUT_DIR / name / spec["output"]
                print("note: " + spec["note"].replace("{output}", str(output)))
    except ERRORS as error:
        print(f"apply failed: {type(error).__name__}: {error}", file=sys.stderr)
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main())
