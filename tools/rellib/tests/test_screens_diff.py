# SPDX-License-Identifier: Apache-2.0
"""tools/rellib/steps/screens_diff.py and the publish gate's use of its summary.
From the repository root: python3 -m unittest tools/rellib/tests/test_screens_diff.py"""
import json
import os
import subprocess
import sys
import tempfile
import unittest
from types import SimpleNamespace

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.dirname(os.path.dirname(HERE)))
SCRIPT = os.path.join(os.path.dirname(HERE), "steps", "screens_diff.py")

from rellib import builtins  # noqa: E402


def catalogue(root, version, screens, clock=None):
    """screens: {code: (colour, text)} written as <root>/<version>/{manifest.json,screens.jsonl,<code>.png}."""
    from PIL import Image
    d = os.path.join(root, version)
    rows = []
    for code, (colour, text) in screens.items():
        os.makedirs(os.path.dirname(os.path.join(d, code)), exist_ok=True)
        Image.new("RGB", (40, 60), colour).save(os.path.join(d, code + ".png"))
        rows.append({"code": code, "file": code + ".png", "text": [text]})
    with open(os.path.join(d, "manifest.json"), "w") as f:
        json.dump({"version": version, "clock": clock}, f)
    with open(os.path.join(d, "screens.jsonl"), "w") as f:
        f.write("\n".join(json.dumps(r) for r in rows) + "\n")


class ScreensDiff(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory(dir=os.environ.get("TMPDIR"))
        self.addCleanup(self.tmp.cleanup)
        self.root = os.path.join(self.tmp.name, "screens")
        self.stage = os.path.join(self.tmp.name, "stage")
        catalogue(self.root, "1.0", {"phone/home/main": ((0, 0, 0), "a"), "phone/same": ((9, 9, 9), "s"),
                                     "phone/old": ((1, 1, 1), "o")})
        catalogue(self.root, "1.1", {"phone/home/main": ((255, 255, 255), "a"), "phone/same": ((9, 9, 9), "s"),
                                     "phone/fresh": ((5, 5, 5), "n")})

    def run_step(self, publish=""):
        env = dict(os.environ, SCREENS_ROOT=self.root, REL_PREVIOUS_VERSION="1.0", SCREENS_REPORT_PUBLISH=publish,
                   SCREENS_PUBLISH_CONF=os.devnull)
        env.pop("REL_DRY_RUN", None)
        r = subprocess.run([sys.executable, SCRIPT, "1.1", self.stage], env=env, capture_output=True, text=True)
        return r, json.load(open(os.path.join(self.stage, "summary.json")))

    def test_no_publish_command_keeps_the_gate_shut(self):
        r, sm = self.run_step()
        self.assertEqual(r.returncode, 1, r.stdout)
        self.assertEqual((sm["changed"], sm["new"], sm["gone"], sm["url"]),
                         (["phone/home/main"], ["phone/fresh"], ["phone/old"], None))
        self.assertTrue(os.path.isfile(os.path.join(self.stage, "report", "index.html")))
        self.assertFalse(os.path.exists(os.path.join(self.stage, "links.json")))

    def test_published_page_exits_zero_with_a_link(self):
        r, sm = self.run_step("echo https://example.test/p/1; true")
        self.assertEqual(r.returncode, 0, r.stdout)
        self.assertEqual(sm["url"], "https://example.test/p/1")
        links = json.load(open(os.path.join(self.stage, "links.json")))
        self.assertEqual(links, [{"label": "Screens 1.1 vs 1.0", "url": "https://example.test/p/1"}])

    def test_volatile_screens_are_listed_apart(self):
        catalogue(self.root, "1.0", {"phone/same": ((9, 9, 9), "s"),
                                     "desktop/settings/devices-none-light": ((0, 0, 0), "Desktop 3DA0")})
        catalogue(self.root, "1.1", {"phone/same": ((9, 9, 9), "s"),
                                     "desktop/settings/devices-none-light": ((255, 255, 255), "Desktop B876")})
        r, sm = self.run_step()
        self.assertEqual(r.returncode, 0, r.stdout)
        self.assertEqual((sm["changed"], sm["volatile"]), ([], ["desktop/settings/devices-none-light"]))
        self.assertIn("0 text edits on 0 screens, 0 layout-only, 0 new, 0 gone, 1 volatile", sm["lines"][0])
        self.assertIn("Volatile: 1 screens", open(os.path.join(self.stage, "report", "index.html")).read())

    def test_changed_screens_grouped_by_text_edit(self):
        old = {"phone/home/main": ((0, 0, 0), "MAIN WALLET"), "phone/a": ((1, 1, 1), "MAIN WALLET"),
               "phone/b": ((2, 2, 2), "Available"), "phone/c": ((3, 3, 3), "same")}
        new = {"phone/home/main": ((200, 0, 0), "WALLET"), "phone/a": ((100, 1, 1), "WALLET"),
               "phone/b": ((2, 200, 2), "Balance"), "phone/c": ((90, 90, 90), "same")}
        catalogue(self.root, "1.0", old)
        catalogue(self.root, "1.1", new)
        r, sm = self.run_step("echo https://example.test/p/1; true")
        self.assertEqual(r.returncode, 0, r.stdout)
        self.assertEqual(sm["edits"], [{"old": ["MAIN WALLET"], "new": ["WALLET"], "codes": ["phone/home/main", "phone/a"]},
                                       {"old": ["Available"], "new": ["Balance"], "codes": ["phone/b"]}])
        self.assertEqual((sm["text_screens"], sm["layout"]), (3, ["phone/c"]))
        self.assertEqual(sm["lines"][0], "Screens vs 1.0: 2 text edits on 3 screens, 1 layout-only, 0 new, 0 gone")
        self.assertIn("MAIN WALLET → WALLET (2)", sm["lines"][1])
        page = open(os.path.join(self.stage, "report", "index.html")).read()
        self.assertIn("<del>MAIN WALLET</del> → <ins>WALLET</ins>", page)
        self.assertIn("Layout only (1)", page)

    def test_baseline_on_another_clock_is_named(self):
        r, sm = self.run_step("echo https://example.test/p/1; true")
        self.assertIsNone(sm["clock"])
        catalogue(self.root, "1.1", {"phone/same": ((9, 9, 9), "s")}, clock=1795176000)
        r, sm = self.run_step("echo https://example.test/p/1; true")
        self.assertIn("1.0 was rendered with clock None, 1.1 with 1795176000", sm["clock"])
        run = SimpleNamespace(steps=[SimpleNamespace(base="screens-diff", id="screens-diff")],
                              status=lambda sid: {"status": "done"}, step_dir=lambda sid: self.stage)
        os.makedirs(os.path.join(self.stage, "out"))
        json.dump(sm, open(os.path.join(self.stage, "out", "summary.json"), "w"))
        self.assertTrue(builtins.screens_diff_lines(run)[1].startswith("Screens clock: 1.0 was rendered"))

    def test_publish_gate_closed_without_a_page(self):
        out = os.path.join(self.stage, "out")
        os.makedirs(out)

        def engine(status, summary, follow_up=None):
            if summary is not None:
                json.dump(summary, open(os.path.join(out, "summary.json"), "w"))
            run = SimpleNamespace(steps=[SimpleNamespace(base="screens-diff", id="screens-diff")],
                                  status=lambda sid: {"status": status}, step_dir=lambda sid: self.stage)
            return SimpleNamespace(run=run, info={"follow_up": follow_up} if follow_up else {})

        shut = {"changed": ["a"], "layout": ["a"], "new": [], "gone": [], "url": None}
        self.assertIn("not published", builtins.screens_diff_block(engine("done", shut)))
        self.assertIsNone(builtins.screens_diff_block(engine("done", dict(shut, url="https://x.test/p"))))
        self.assertIsNone(builtins.screens_diff_block(engine("done", dict(shut, changed=[]))))
        self.assertIn("nobody has seen", builtins.screens_diff_block(engine("skipped", shut)))
        self.assertIsNone(builtins.screens_diff_block(engine("skipped", shut, {"run_id": "r"})))
        os.remove(os.path.join(out, "summary.json"))
        self.assertIn("no readable", builtins.screens_diff_block(engine("done", None)))
        self.assertEqual(builtins.screens_diff_lines(engine("done", dict(shut, url="https://x.test/p")).run),
                         ["Screens vs None: 0 text edits on 0 screens, 1 layout-only, 0 new, 0 gone · "
                          "https://x.test/p"])


if __name__ == "__main__":
    unittest.main()
