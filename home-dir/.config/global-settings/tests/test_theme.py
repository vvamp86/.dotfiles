"""python3 -m unittest discover tests"""
import json
import shutil
import subprocess
import sys
import tempfile
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "lib"))

from render import render  # noqa: E402
from theme import MODES, flat, load_apps, load_theme, palette_names, read  # noqa: E402


class ThemeTest(unittest.TestCase):
    def test_every_palette_renders_every_app(self):
        apps = load_apps()
        for palette in palette_names():
            for mode in MODES:
                with self.subTest(palette=palette, mode=mode):
                    theme = load_theme(palette, mode, apps)
                    self.assertEqual(len(render(theme, apps, apps)), len(apps))

    def test_link_destinations_are_unique(self):
        links = [link for spec in load_apps().values() for link in spec["link"]]
        self.assertEqual(len(links), len(set(links)))

    @unittest.skipUnless(shutil.which("node"), "needs node")
    def test_browser_editor_matches_python(self):
        apps = load_apps()
        roles = read("roles.yaml")
        data = {"rules": read("shades.yaml"),
                "theme": {"ui": roles["shared"], "ui_light": roles["light"],
                          **{name: spec["colors"] for name, spec in apps.items()}}}
        cases = [(p, m) for p in palette_names() for m in MODES]
        script = (f"global.DATA = {json.dumps(data)};\n"
                  f"const {{generate}} = require({json.dumps(str(ROOT / 'lib' / 'preview.js'))});\n"
                  f"const cases = {json.dumps([[read(f'palettes/{p}.yaml'), m] for p, m in cases])};\n"
                  "console.log(JSON.stringify(cases.map(([s, m]) => generate(s, m).settings)));")
        with tempfile.TemporaryDirectory() as folder:
            path = Path(folder, "parity.js")
            path.write_text(script)
            found = json.loads(subprocess.check_output(["node", str(path)]))
        for (palette, mode), settings in zip(cases, found):
            theme = load_theme(palette, mode, apps)
            expected = dict(flat({k: theme[k] for k in ("ui", *apps)}))
            self.assertEqual(settings, expected, f"{palette} {mode}")


if __name__ == "__main__":
    unittest.main()
