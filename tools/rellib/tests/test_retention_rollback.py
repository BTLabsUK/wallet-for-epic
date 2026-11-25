# SPDX-License-Identifier: Apache-2.0
"""Cleanup keeps exactly the current and the previous release; rollback re-signs the previous
release with a serial above the bad one, which an app that read the bad one accepts while the
old file put back is refused."""
import pathlib
import json
import os
import subprocess
import time
import unittest

from support import Base, REPO
from rellib import retention, rollback
from rellib.engine import Engine
from rellib.run import Run, write_json

BP = os.path.expanduser(os.environ.get("BTLABS_PUBLIC", "~/code/btlabs-public"))
TOOL = os.path.join(BP, "tool/btlabs_sign.py")


def fake_run(root, version, published_at=None, test=False, dry=False, files=()):
    path, run_id = Run.next_path(root, version)
    r = Run.create(root, version, {"version": version, "commit": "c" * 40, "scope": {}, "test": test, "dry": dry},
                   "", [])
    for name in files:
        with open(os.path.join(r.files, name), "w") as f:
            f.write(name)
    if published_at:
        pubs = retention.published(root)
        pubs.append({"version": version, "run_id": r.info["run_id"], "run": r.path, "at": published_at, "tag": f"v{version}"})
        write_json(os.path.join(root, "published.json"), pubs)
    time.sleep(1.01)  # creation order is by second
    return r


class RetentionTest(Base):
    def test_keeps_exactly_current_and_previous(self):
        a = fake_run(self.root, "26.10.22", "1")
        b = fake_run(self.root, "26.10.23", "2")
        b_fail = fake_run(self.root, "26.10.24")          # a failed attempt
        c = fake_run(self.root, "26.10.24", "3")           # the current release
        t = fake_run(self.root, "26.10.24", test=True)     # a test run of the current version
        n1 = fake_run(self.root, "26.10.25")               # candidate, older run
        n2 = fake_run(self.root, "26.10.25", dry=True)     # candidate, newest run
        p = retention.plan(self.root)
        self.assertEqual(sorted(p["keep"]), sorted([b.path, c.path, n2.path]))
        self.assertEqual(sorted(p["remove"]), sorted([a.path, b_fail.path, t.path, n1.path]))
        res = retention.apply(self.root, REPO, lambda *x: None)
        self.assertEqual(sorted(res["removed"]), sorted([a.path, b_fail.path, t.path, n1.path]))
        for x in (b, c, n2):
            self.assertTrue(os.path.isdir(x.path))
        for x in (a, b_fail, t, n1):
            self.assertFalse(os.path.exists(x.path))
        self.assertFalse(os.path.exists(os.path.dirname(a.path)))  # empty version folder gone
        self.assertEqual([p["version"] for p in retention.published(self.root)], ["26.10.23", "26.10.24"])
        # A second cleanup changes nothing.
        self.assertEqual(retention.apply(self.root, REPO, lambda *x: None)["removed"], [])

    def test_after_a_rollback_the_older_version_is_current(self):
        a = fake_run(self.root, "26.10.23", "1")
        b = fake_run(self.root, "26.10.24", "2")
        rb = fake_run(self.root, "26.10.23", "3")  # rollback run, published last
        p = retention.plan(self.root)
        self.assertEqual(sorted(p["keep"]), sorted([rb.path, b.path]))
        self.assertEqual(p["remove"], [a.path])

    def test_nothing_published_keeps_the_newest(self):
        a = fake_run(self.root, "26.10.24")
        b = fake_run(self.root, "26.10.25")
        self.assertEqual(retention.plan(self.root)["keep"], [b.path])

    def test_a_run_in_progress_is_never_removed(self):
        a = fake_run(self.root, "26.10.24")
        b = fake_run(self.root, "26.10.25")
        a.lock()
        try:
            p = retention.plan(self.root)
            self.assertEqual(p["remove"], [])
            self.assertTrue(any("working on it" in w for w in p["kept"]))
        finally:
            a.unlock()
        self.assertEqual(retention.plan(self.root)["remove"], [a.path])

    def test_test_runs_are_never_published(self):
        r = fake_run(self.root, "26.10.25", test=True)
        retention.mark_published(r)
        self.assertEqual(retention.published(self.root), [])
        self.assertIn("published_scratch", Run(r.path).info)


@unittest.skipUnless(os.path.isfile(TOOL), "btlabs-public is not checked out")
class RollbackTest(Base):
    def signed_release(self, version, serial):
        """A published run with test-signed manifests and their payloads."""
        r = fake_run(self.root, version, files=[f"epic-cash-mobile-{version}-arm64-v8a.apk"])
        m = os.path.join(r.path, "manifests")
        ring = os.path.join(m, "ring.json")
        subprocess.run(["python3", TOOL, "keyring", "--out", ring, os.path.join(BP, "testdata/keys/test-a.pub.json")], check=True,
                       capture_output=True)
        url = "https://examples.btlabs.uk/epic-cash-wallets/downloads/"
        apk = os.path.join(r.files, f"epic-cash-mobile-{version}-arm64-v8a.apk")
        import hashlib
        sha = hashlib.sha256(pathlib.Path(apk).read_bytes()).hexdigest()
        payload = {"schema": 1, "serial": serial, "issued_at": time.strftime("%Y-%m-%dT%H:%M:%SZ", time.gmtime(serial)),
                   "expires_at": time.strftime("%Y-%m-%dT%H:%M:%SZ", time.gmtime(serial + 182 * 86400)),
                   "packageName": "uk.btlabs.btwallet", "versionName": version,
                   "apks": [{"abi": "arm64-v8a", "versionCode": 1, "url": url + os.path.basename(apk), "sha256": sha,
                             "size": os.path.getsize(apk)}]}
        import copy
        cfg = os.path.join(REPO, "app/assets/config/app-config.toml")
        v2 = copy.deepcopy(payload)
        v2["apks"][0]["url"] = "https://epiccash.btlabs.uk/releases/downloads/" + os.path.basename(apk)
        for p, e, pl, extra in (("update.payload.json", "update.json", payload, []),
                                ("update-v2.payload.json", "update-v2.json", v2, ["--app-config", cfg])):
            write_json(os.path.join(m, p), pl)
            subprocess.run(["python3", TOOL, "sign", "--type", "update", "--key", os.path.join(BP, "testdata/keys/test-a.key"),
                            "--keyring", ring, "--payload", os.path.join(m, p), "--out", os.path.join(m, e)] + extra,
                           check=True, capture_output=True)
        pubs = retention.published(self.root)
        pubs.append({"version": version, "run_id": r.info["run_id"], "run": r.path, "at": str(serial), "tag": f"v{version}"})
        write_json(os.path.join(self.root, "published.json"), pubs)
        r.info["scope"] = {"publish": {"target": "scratch", "manifests": True, "notes": ""},
                           "platforms": {"android": True, "linux": False, "windows": False, "macos": False, "ios": False},
                           "variants": {"tor": True, "notor": False}, "stores": {"play": False}, "skip": {},
                           "previous": {"dir": "", "version": "", "ref": ""},
                           "test": True, "version": version}
        r.save_info()
        return r, ring

    def verify(self, envelope, ring, state=None, write_state=None):
        cmd = ["python3", TOOL, "verify", "--type", "update", "--keyring", ring, "--envelope", envelope]
        if state:
            cmd += ["--state", state]
        if write_state:
            cmd += ["--write-state", write_state]
        p = subprocess.run(cmd, capture_output=True, text=True)
        return p.returncode, p.stdout + p.stderr

    def test_rollback_resigns_above_the_bad_serial(self):
        now = int(time.time())
        good, ring = self.signed_release("26.10.23", now - 7200)
        bad, _ = self.signed_release("26.10.24", now - 60)
        # An app that read the bad manifest keeps its serial.
        state = os.path.join(self.tmp, "app-state.json")
        rc, out = self.verify(os.path.join(bad.path, "manifests/update.json"), ring, write_state=state)
        self.assertEqual(rc, 0, out)
        # Putting the old file back is what 26.10.24's rollback did: the app refuses it.
        rc, out = self.verify(os.path.join(good.path, "manifests/update.json"), ring, state=state)
        self.assertNotEqual(rc, 0, "an older serial must be refused")
        # tools/rel rollback: a run of the good version, re-signed with a higher serial.
        b, g = rollback.choose(self.root)
        self.assertEqual((b["version"], g["version"]), ("26.10.24", "26.10.23"))
        run = rollback.make_run(self.root, self.pipeline, self.hosts, REPO, b, g, True,
                                {"host": {}, "path": {}, "node": "", "epicbox": ""})
        self.assertEqual([s.id for s in run.steps][:2], ["rollback-resign", "rollback-gate"])
        self.hosts["host"]["signer"] = {"btlabs_public": BP}
        eng = Engine(run, self.pipeline, self.hosts, REPO)
        st = eng.execute(run.step("rollback-resign"))
        self.assertEqual(st["status"], "done", st.get("note"))
        self.assertGreater(st["serial"], now - 60)
        self.assertIn("Desktops already on 26.10.24", st["note"])
        rc, out = self.verify(os.path.join(run.path, "manifests/update.json"), os.path.join(run.path, "manifests/test-keyring.json"),
                              state=state)
        self.assertEqual(rc, 0, f"the re-signed rollback must be accepted by an app that read the bad one: {out}")
        self.assertIn("26.10.23", out + json.dumps(json.loads(pathlib.Path(os.path.join(run.path, "manifests/update.payload.json")).read_text())))
        # The gate in front of it fails closed like the publish gate.
        os.environ["REL_FAKE_GATE"] = "held"
        eng2 = self.engine(run)
        self.assertEqual(eng2.execute(run.step("rollback-gate"))["status"], "held")

    def test_rollback_refreshes_github_when_the_bad_release_had_it(self):
        from rellib.cli import Lenient
        from rellib.config import Pipeline, load_scope
        pipe = Pipeline.load(os.path.join(REPO, "release/pipeline.toml"))
        ctx = {"host": Lenient({}, "host"), "path": Lenient({}, "path"), "node": "", "epicbox": "", "rel": REPO}
        for bad_github, want in ((False, "1"), (True, "1")):  # GitHub's latest copy is replaced either way
            root = os.path.join(self.tmp, f"gh-{bad_github}")
            os.makedirs(root)
            for v, gh in (("26.10.23", False), ("26.10.24", bad_github)):
                r = fake_run(root, v, published_at=str(int(time.time())), files=[f"epic-cash-mobile-{v}-arm64-v8a.apk"])
                r.info["scope"] = load_scope(None, v, only="android", sets=[f"publish.github={str(gh).lower()}"])
                r.save_info()
            b, g = rollback.choose(root)
            run = rollback.make_run(root, pipe, self.hosts, REPO, b, g, False, ctx)
            by = {x.base: x for x in run.steps}
            self.assertNotIn("publish-github-release", by)  # the good release's GitHub Release stays as it is
            self.assertEqual(by["publish-manifests"].env["GITHUB_UPDATE_JSON"], want)
            self.assertEqual(by["publish-page"].env["REL_GITHUB"], "0")  # the good release had no GitHub Release

    def test_rollback_needs_a_kept_previous_release(self):
        with self.assertRaises(ValueError):
            rollback.choose(self.root)
        self.signed_release("26.10.24", int(time.time()))
        with self.assertRaises(ValueError):
            rollback.choose(self.root)



class PublishedByHandTest(unittest.TestCase):
    """26.10.23 and 26.10.24-r2 went out by hand: G4 takes the newest of them as the previous release."""

    def test_newest_by_version_with_its_folder(self):
        import tempfile
        root = tempfile.mkdtemp()
        d23, d24 = os.path.join(root, "26.10.23"), os.path.join(root, "26.10.24-r2")
        os.makedirs(d23)
        os.makedirs(d24)
        write_json(os.path.join(root, "published-by-hand.json"), [
            {"version": "26.10.24", "dir": d24, "tag": "v26.10.24-r2"},
            {"version": "26.10.9", "dir": d23, "tag": "v26.10.9"},
        ])
        got = retention.published_by_hand(root)
        self.assertEqual([p["version"] for p in got], ["26.10.9", "26.10.24"])
        self.assertEqual(got[-1]["tag"], "v26.10.24-r2")

    def test_missing_file_is_empty(self):
        import tempfile
        self.assertEqual(retention.published_by_hand(tempfile.mkdtemp()), [])


class OldRunTest(Base):
    """A run folder made before the release tool was cut down (26.11.4 run-16, trimmed: trust and
    screens-check steps, a [proof] scope, proof fields in status.json) still loads."""
    FIXTURE = os.path.join(os.path.dirname(__file__), "fixtures", "old-run-26.11.4")

    def old_run(self):
        import shutil
        path = os.path.join(self.root, "26.11.4", "run-16")
        shutil.copytree(self.FIXTURE, path)
        info = json.loads(pathlib.Path(path, "run.json").read_text())
        info["run"] = path
        write_json(os.path.join(path, "run.json"), info)
        for d in ("files", "extra", "manifests"):
            os.makedirs(os.path.join(path, d), exist_ok=True)
        return Run(path)

    def rel(self, *args):
        import io
        from contextlib import redirect_stderr, redirect_stdout
        from rellib.cli import main
        out, err = io.StringIO(), io.StringIO()
        with redirect_stdout(out), redirect_stderr(err):
            code = main(["--state-root", self.root, "--hosts", os.path.join(self.tmp, "no-hosts.toml"), *args])
        return code, out.getvalue() + err.getvalue()

    def test_status_report_runs_cleanup_and_rollback_read_an_old_run(self):
        run = self.old_run()
        self.assertIn("trust-linux-tor", [x.id for x in run.steps])
        self.assertEqual(run.status("trust-linux-tor")["status"], "done")
        for args in (("status", "--run", "26.11.4"), ("report", "--run", "26.11.4"), ("runs",), ("cleanup", "--dry-run")):
            code, out = self.rel(*args)
            self.assertNotIn("Traceback", out, args)
            self.assertEqual(code, 0, (args, out))
        code, out = self.rel("status", "--run", "26.11.4")
        self.assertIn("trust-linux-tor", out)
        # Rollback to the old release: its [proof] scope plans the publish steps of today's pipeline.
        pubs = [{"version": "26.11.4", "run_id": run.info["run_id"], "run": run.path, "at": "1", "tag": "v26.11.4"}]
        write_json(os.path.join(self.root, "published.json"), pubs)
        bad = fake_run(self.root, "26.11.5", published_at="2")
        b, g = rollback.choose(self.root)
        self.assertEqual((b["version"], g["version"]), ("26.11.5", "26.11.4"))
        from rellib.cli import Lenient
        from rellib.config import Pipeline
        pipe = Pipeline.load(os.path.join(REPO, "release/pipeline.toml"))
        made = rollback.make_run(self.root, pipe, self.hosts, REPO, b, g, True,
                                 {"host": Lenient({}, "host"), "path": Lenient({}, "path"), "rel": REPO})
        self.assertEqual([s.id for s in made.steps][:2], ["rollback-resign", "rollback-gate"])
        self.assertEqual([s.base for s in made.steps][2:], ["publish-downloads", "publish-page", "publish-manifests",
                                                            "verify-live"])
        self.assertEqual(bad.info["version"], "26.11.5")


if __name__ == "__main__":
    unittest.main()
