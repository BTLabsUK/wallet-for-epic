# SPDX-License-Identifier: Apache-2.0
"""G6 read back of the update sources: every address the apps read, GitHub's latest release
included, decodes to the live version at the live serial or above. A fake fetch: nothing here
talks to the network."""
import base64
import json
import os
import tempfile
import unittest

import support  # noqa: F401  (puts tools/ on sys.path)
from rellib import builtins

SITE = "https://site.example/api/v1/update.json"
PAGES = "https://raw.example/main/update-v2.json"
GITHUB = "https://github.example/releases/latest/download/update-v2.json"


def envelope(version, serial):
    payload = {"schema": 1, "serial": serial, "versionName": version}
    return json.dumps({"payloadType": "update", "payload": base64.b64encode(json.dumps(payload).encode()).decode(),
                       "signatures": []}).encode()


class SourceReadBackTest(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.live = os.path.join(self.tmp.name, "update-v2.json")
        with open(self.live, "wb") as f:
            f.write(envelope("26.11.6", 1795367608))
        self.lines = []

    def tearDown(self):
        self.tmp.cleanup()

    def check(self, served, tries=1):
        reads = []

        def fetch(url):
            reads.append(url)
            body = served[url]
            if isinstance(body, list):
                body = body.pop(0) if len(body) > 1 else body[0]
            if isinstance(body, Exception):
                raise body
            return body
        out = builtins.source_problems([SITE, PAGES, GITHUB], self.live, self.lines.append,
                                       fetch_url=fetch, tries=tries, wait_s=0)
        return out, reads

    def test_all_sources_on_the_live_release(self):
        same = envelope("26.11.6", 1795367608)
        out, reads = self.check({SITE: same, PAGES: same, GITHUB: envelope("26.11.6", 1795367700)})
        self.assertEqual(out, [])
        self.assertEqual(reads, [SITE, PAGES, GITHUB])

    def test_github_copy_with_an_older_version_and_higher_serial_fails(self):
        # 26.11.6: the rollback spare of 26.11.5 on GitHub's latest release.
        same = envelope("26.11.6", 1795367608)
        out, _ = self.check({SITE: same, PAGES: same, GITHUB: envelope("26.11.5", 1795431251)})
        self.assertEqual(len(out), 1)
        self.assertIn(GITHUB, out[0])
        self.assertIn("serves 26.11.5 (serial 1795431251)", out[0])

    def test_lower_serial_of_the_live_version_fails(self):
        same = envelope("26.11.6", 1795367608)
        out, _ = self.check({SITE: same, PAGES: envelope("26.11.6", 1795367000), GITHUB: same})
        self.assertEqual(len(out), 1)
        self.assertIn(PAGES, out[0])
        self.assertIn("below the live serial", out[0])

    def test_unreadable_source_fails(self):
        same = envelope("26.11.6", 1795367608)
        out, _ = self.check({SITE: same, PAGES: same, GITHUB: OSError("404")})
        self.assertEqual(len(out), 1)
        self.assertIn("unreadable", out[0])

    def test_a_stale_cache_is_read_again(self):
        same = envelope("26.11.6", 1795367608)
        out, reads = self.check({SITE: same, PAGES: [envelope("26.11.5", 1795300000), same], GITHUB: same}, tries=3)
        self.assertEqual(out, [])
        self.assertEqual(reads.count(PAGES), 2)


if __name__ == "__main__":
    unittest.main()
