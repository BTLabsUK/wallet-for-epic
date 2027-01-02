# SPDX-License-Identifier: Apache-2.0
"""The engine on fake steps: order, outputs, failures and hints, resume, gates (fail closed),
skips, the publish phase and exit codes."""
import pathlib
import json
import os
import shutil
import subprocess
import time
import unittest

from support import FAKE_PIPELINE, REPO, Base
from rellib import builtins
from rellib.engine import EXIT_DENIED, EXIT_FAILED, EXIT_OK, EXIT_PREFLIGHT, EXIT_WAITING, Engine


class EngineTest(Base):
    def test_builds_run_and_outputs_are_collected(self):
        run = self.make_run(only="android,linux", sets=["publish.manifests=false"])
        eng = self.engine(run)
        code = eng.drive(self.build_ids(run))
        self.assertEqual(code, EXIT_WAITING)  # stops at the publish gate
        self.assertEqual(run.status("publish-gate")["status"], "waiting")
        files = sorted(os.listdir(run.files))
        self.assertEqual(files, ["bt-wallet-26.10.25-android-arm64-v8a.apk", "bt-wallet-26.10.25-linux-x86_64.AppImage",
                                 "bt-wallet-26.10.25-notor-android-arm64-v8a.apk", "bt-wallet-26.10.25-notor-linux-x86_64.AppImage"])
        self.assertTrue(os.path.isfile(os.path.join(run.extra, "emulator/x-notor.apk")))
        st = run.status("build-android-tor")
        self.assertEqual(st["outputs"]["bt-wallet-26.10.25-android-arm64-v8a.apk"]["bytes"], 2000000)
        self.assertNotIn("publish", self.calls())  # nothing outward in the build phase
        self.assertIn("check", self.calls())
        ev = [e["event"] for e in run.events()]
        self.assertIn("start", ev)
        self.assertIn("end", ev)
        metrics = pathlib.Path(os.path.join(self.root, "metrics.jsonl")).read_text()
        self.assertIn('"base": "build-android"', metrics)
        line = next(json.loads(x) for x in metrics.splitlines() if '"step": "build-android-tor"' in x)
        self.assertTrue(line["started"] and line["ended"] and line["lane"])
        self.assertIn("step build-android-tor running", self.relmsg_calls())

    def test_load_sampler_peaks_per_step_and_overlaps(self):
        from rellib.load import LoadSampler
        ls = LoadSampler(interval=0.05)
        ls.start()
        ls.step_started("a")
        ls.step_started("b")
        time.sleep(0.3)
        b = ls.step_ended("b")
        a = ls.step_ended("a")
        ls.stop()
        for f in (a, b):
            self.assertGreater(f["mem_peak_gb"], 0)
            self.assertIn("cpu_avg_pct", f)
        self.assertEqual(a["beside"], ["b"])
        ov = ls.take_overlaps()
        self.assertEqual([o["steps"] for o in ov], [["a", "b"]])
        self.assertEqual(ls.take_overlaps(), [])
        self.assertEqual(ls.step_ended("never"), {})

    def test_failure_stops_dependents_gives_hint_and_exit_20(self):
        pathlib.Path(os.path.join(self.src, "fail-notor")).touch()
        run = self.make_run(only="android,linux", sets=["publish.manifests=false"])
        eng = self.engine(run)
        eng.failures = [{"id": "fake", "steps": ["build-android"], "pattern": "test ! -e", "hint": "remove the fail file"}]
        code = eng.drive(self.build_ids(run))
        self.assertEqual(code, EXIT_FAILED)
        st = run.status("build-android-notor")
        self.assertEqual(st["status"], "failed")
        self.assertEqual(st["hint"], "remove the fail file")
        self.assertEqual(run.status("check")["status"], "pending")
        self.assertIn("alert build-android-notor failed", self.relmsg_calls())
        self.assertIn("--no-alert", self.relmsg_calls())

    def test_known_failure_hint(self):
        run = self.make_run(only="android", sets=["publish.manifests=false"])
        eng = self.engine(run)
        eng.failures = [{"id": "nospace", "pattern": "No space left", "hint": "free disk"}]
        s = run.step("build-android-tor")
        s.run = "echo 'write: No space left on device'; exit 1"
        st = eng.execute(s)
        self.assertEqual(st["hint"], "free disk")
        self.assertEqual(st["known"], ["nospace"])
        self.assertIn("free disk", self.relmsg_calls())

    def test_resume_keeps_done_steps_and_reruns_failed(self):
        pathlib.Path(os.path.join(self.src, "fail-notor")).touch()
        run = self.make_run(only="android,linux", sets=["publish.manifests=false"])
        eng = self.engine(run)
        self.assertEqual(eng.drive(self.build_ids(run)), EXIT_FAILED)
        first = self.calls().count("build tor")
        os.remove(os.path.join(self.src, "fail-notor"))
        for sid in self.build_ids(run):
            if run.status(sid)["status"] == "failed":
                run.set_status(sid, retry=True)
        eng2 = Engine(run, self.pipeline, self.hosts, eng.repo, relmsg=eng.relmsg)
        self.assertEqual(eng2.drive(self.build_ids(run)), EXIT_WAITING)
        self.assertEqual(self.calls().count("build tor"), first)  # not built again
        self.assertEqual(self.calls().count("build notor"), 2)
        self.assertEqual(run.status("build-android-notor")["attempts"], 2)
        self.assertTrue(os.path.isfile(os.path.join(run.step_dir("build-android-notor"), "attempt-1.log")))
        self.assertTrue(os.path.isfile(os.path.join(run.step_dir("build-android-notor"), "attempt-2.log")))

    def test_missing_output_fails(self):
        run = self.make_run(only="android", sets=["publish.manifests=false"])
        eng = self.engine(run)
        s = run.step("build-android-tor")
        s.run = "true"
        st = eng.execute(s)
        self.assertEqual(st["status"], "failed")
        self.assertIn("outputs missing", st["note"])

    def test_same_inputs_reuse_an_earlier_passing_build(self):
        a = self.make_run(only="linux", sets=["publish.manifests=false"])
        self.engine(a).drive(self.build_ids(a))
        self.assertEqual(self.calls().count("linux tor"), 1)
        key = a.status("build-linux-tor")["reuse_key"]
        b = self.make_run(only="linux", sets=["publish.manifests=false"])
        self.engine(b).drive(self.build_ids(b))
        st = b.status("build-linux-tor")
        self.assertEqual(self.calls().count("linux tor"), 1, "not built again")
        self.assertEqual((st["status"], st["reuse_key"]), ("done", key))
        self.assertIn("reused from", st["note"])
        self.assertTrue(os.path.isfile(os.path.join(b.files, "bt-wallet-26.10.25-linux-x86_64.AppImage")))
        # Its files gone or changed: no reuse, it builds.
        os.remove(os.path.join(a.files, "bt-wallet-26.10.25-linux-x86_64.AppImage"))
        os.remove(os.path.join(b.files, "bt-wallet-26.10.25-linux-x86_64.AppImage"))
        c = self.make_run(only="linux", sets=["publish.manifests=false"])
        self.engine(c).drive(self.build_ids(c))
        self.assertEqual(self.calls().count("linux tor"), 2)
        # Another version is another key.
        d = self.make_run(version="26.10.26", only="linux", sets=["publish.manifests=false"])
        self.engine(d).drive(self.build_ids(d))
        self.assertEqual(self.calls().count("linux tor"), 3)

    def test_a_new_build_id_alone_reuses_the_build_and_names_its_commit(self):
        def build(commit):
            run = self.make_run(only="linux", sets=["publish.manifests=false"])
            run.info["commit"] = commit
            run.save_info()
            for s in run.steps:
                if s.base == "build-linux":
                    s.env["WFE_BUILD_ID"] = commit[:7]
            self.engine(run).drive(self.build_ids(run))
            return run, run.status("build-linux-tor")

        first, st = build("c" * 40)
        by = os.path.join(first.step_dir("build-linux-tor"), "out", "built_by.json")
        bundle = os.path.join(os.path.dirname(by), "attestations", "app.json")
        os.makedirs(os.path.dirname(bundle), exist_ok=True)
        for path, text in ((by, '{"via": "hosted"}'), (bundle, "{}")):
            with open(path, "w") as f:
                f.write(text)
        earlier = [first.path]
        for commit in ("d" * 40, "e" * 40):  # the second reuses a reuse
            run, st = build(commit)
            self.assertIn("reused from", st["note"])
            self.assertEqual((st["built_commit"], st["build_id"]), ("c" * 40, "c" * 7))
            self.assertTrue(os.path.isfile(os.path.join(run.step_dir("build-linux-tor"), "out", "attestations",
                                                        "app.json")))
            earlier.append(run.path)
        for path in earlier[:-1]:  # as cleanup removes earlier runs, the reused one with them
            shutil.rmtree(path)
        step = next(s for s in run.steps if s.id == "build-linux-tor")
        self.assertEqual(builtins.built_by(self.engine(run), step)["via"], "hosted")
        self.assertEqual(self.calls().count("linux tor"), 1, "not built again")

    def test_reuse_key_follows_the_content_of_the_paths(self):
        from rellib import reuse
        head = subprocess.run(["git", "-C", REPO, "rev-parse", "HEAD"], capture_output=True, text=True).stdout.strip()
        app = reuse.path_id(REPO, head, "app")
        no_tests = reuse.path_id(REPO, head, "app", ["app/test"])
        self.assertNotEqual(app, no_tests)
        self.assertEqual(no_tests, reuse.path_id(REPO, head, "app", ["app/test"]))
        self.assertEqual(reuse.path_id(REPO, head, "no/such/path"), "missing")

    def gate(self, answer, relmsg=True, taint=False):
        run = self.make_run(only="android", sets=["publish.manifests=false"])
        if taint:
            run.taint("a step ran with unmet needs")
        eng = self.engine(run, relmsg=relmsg)
        os.environ["REL_FAKE_GATE"] = answer
        eng.drive(self.build_ids(run))
        return run, eng

    def test_gate_approved(self):
        run, eng = self.gate("approved")
        self.assertEqual(run.status("publish-gate")["status"], "done")
        self.assertIn("approved by the owner via telegram", run.status("publish-gate")["note"])
        self.assertEqual(eng.exit_code(self.build_ids(run)), EXIT_OK)

    def test_gate_fails_closed(self):
        for answer, status, code in (("pending", "waiting", EXIT_WAITING), ("held", "held", EXIT_DENIED),
                                     ("error", "closed", EXIT_DENIED), ("crash", "closed", EXIT_DENIED),
                                     ("approved-but-exit1", "closed", EXIT_DENIED)):
            with self.subTest(answer=answer):
                run, eng = self.gate(answer)
                self.assertEqual(run.status("publish-gate")["status"], status)
                self.assertEqual(eng.exit_code(self.build_ids(run)), code)
        run, eng = self.gate("approved", relmsg=False)
        self.assertEqual(run.status("publish-gate")["status"], "closed")
        run, eng = self.gate("approved", taint=True)
        self.assertEqual(run.status("publish-gate")["status"], "closed")
        self.assertIn("tainted", run.status("publish-gate")["note"])

    def test_gate_reasks_and_keeps_its_id(self):
        run, eng = self.gate("pending")
        os.environ["REL_FAKE_GATE"] = "approved"
        st = eng.execute(run.step("publish-gate"))
        self.assertEqual(st["status"], "done")
        self.assertEqual(self.relmsg_calls().count(" gate publish "), 1)  # opened once, polled twice
        self.assertEqual(run.info["gates"]["publish"]["gate_id"], 3)

    def test_relay_rate_limit_is_waited_out_never_an_answer(self):
        os.environ["REL_FAKE_BUSY"] = "3"
        run, eng = self.gate("approved")
        self.assertEqual(run.status("publish-gate")["status"], "done")
        self.assertTrue(any(e["event"] == "relmsg" and e.get("status") == "retry" or "retry" in json.dumps(e)
                            for e in run.events()))

    def test_relay_down_is_asked_once_more_then_left_alone(self):
        os.environ["REL_FAKE_DOWN"] = "1"
        run, eng = self.gate("approved")
        self.assertEqual(run.status("publish-gate")["status"], "closed")  # fail closed
        calls = self.relmsg_calls().splitlines()
        self.assertEqual(len([c for c in calls if " start " in f" {c} "]), 4)  # start: three waits
        self.assertLessEqual(len(calls), 8)  # nothing else retried once the relay was found down

    def test_publish_phase_only_after_gate_and_skips_recorded(self):
        run = self.make_run(only="android", sets=["publish.manifests=false", "publish.github=false"],
                             skips=["publish-source=token renewal"])
        os.environ["REL_FAKE_GATE"] = "approved"
        eng = self.engine(run)
        eng.drive(self.build_ids(run))
        self.assertEqual(run.status("publish-downloads")["status"], "pending")
        code = eng.drive([s.id for s in run.steps])
        self.assertEqual(code, EXIT_OK)
        self.assertEqual(run.status("publish-downloads")["status"], "done")  # scratch target
        self.assertEqual(run.status("publish-source")["status"], "skipped")
        self.assertEqual(run.status("publish-source")["reason"], "token renewal")

    def test_warn_only_failure_warns_and_holds_nothing(self):
        import tomllib
        from rellib.config import Pipeline
        from support import FAKE_PIPELINE
        self.pipeline = Pipeline(tomllib.loads(FAKE_PIPELINE + """
[step.after]
publish = true
warn_only = true
needs = ["publish-source"]
run = "echo after >> {src}/calls; mkdir -p {stage}; echo '[{\\"label\\": \\"L\\", \\"url\\": \\"https://x.example/\\"}]' > {stage}/links.json; exit 3"

[step.last]
kind = "publish"
needs = ["after"]
run = "echo last >> {src}/calls"
scratch = "scratch_noop"
"""))
        run = self.make_run(only="android", sets=["publish.manifests=false", "publish.github=false"])
        os.environ["REL_FAKE_GATE"] = "approved"
        eng = self.engine(run)
        eng.drive(self.build_ids(run))
        code = eng.drive([s.id for s in run.steps])
        self.assertEqual(code, EXIT_OK)
        st = run.status("after")
        self.assertEqual((st["status"], st.get("warned")), ("done", True))
        self.assertIn("WARNING, not blocking", st["note"])
        self.assertEqual(run.status("last")["status"], "done")
        self.assertIn("last", self.calls())
        self.assertEqual(next(r for r in run.summary_rows() if r["id"] == "after")["status"], "warned")
        relmsg = pathlib.Path(os.path.join(self.tmp, "relmsg.calls")).read_text()
        self.assertIn("step after failed", relmsg)       # shown as failed in the live message …
        self.assertNotIn("alert after failed", relmsg)   # … with no alert,
        self.assertNotIn("link L", relmsg)                # and a failed step's links are not shown

    def test_needs_ok_skips_the_step_after_a_warned_need_and_the_rest_runs(self):
        import tomllib
        from rellib.config import ConfigError, Pipeline
        from support import FAKE_PIPELINE
        extra = """
[step.screens]
warn_only = true
needs = ["scope"]
run = "echo screens >> {src}/calls; test ! -e {src}/fail-screens"

[step.screens-publish]
kind = "publish"
skippable = true
needs = ["publish-source", "screens"]
needs_ok = ["screens"]
run = "echo screens-publish >> {src}/calls"
scratch = "scratch_noop"

[step.cleanup]
kind = "publish"
needs = ["screens-publish"]
run = "echo cleanup >> {src}/calls"
scratch = "scratch_noop"
"""
        with self.assertRaises(ConfigError):
            Pipeline(tomllib.loads(FAKE_PIPELINE + extra.replace('needs_ok = ["screens"]', 'needs_ok = ["check"]')))
        for fail in (False, True):
            with self.subTest(screens_fail=fail):
                self.tearDown()
                self.setUp()
                self.pipeline = Pipeline(tomllib.loads(FAKE_PIPELINE + extra))
                if fail:
                    pathlib.Path(os.path.join(self.src, "fail-screens")).touch()
                run = self.make_run(only="android", sets=["publish.manifests=false", "publish.github=false"])
                os.environ["REL_FAKE_GATE"] = "approved"
                eng = self.engine(run)
                eng.drive(self.build_ids(run))
                self.assertEqual(eng.drive([s.id for s in run.steps]), EXIT_OK)
                st = run.status("screens-publish")
                if fail:
                    self.assertEqual(run.status("screens")["warned"], True)
                    self.assertEqual(st["status"], "skipped")
                    self.assertIn("screens failed (warn_only)", st["note"])
                    self.assertNotIn("screens-publish", self.calls())
                else:
                    self.assertEqual(st["status"], "done")
                    self.assertIn("screens-publish", self.calls())
                self.assertEqual(run.status("cleanup")["status"], "done")
                self.assertIn("cleanup", self.calls())

    def test_warn_only_is_refused_on_a_gate_or_build(self):
        import tomllib
        from rellib.config import ConfigError, Pipeline
        from support import FAKE_PIPELINE
        for extra in ('[step.g]\nkind = "gate"\nwarn_only = true\n',
                      '[step.b]\nrun = "true"\noutputs = ["x"]\nwarn_only = true\n'):
            with self.assertRaises(ConfigError):
                Pipeline(tomllib.loads(FAKE_PIPELINE + extra))

    def test_preflight_failure_is_exit_30(self):
        run = self.make_run(only="android", sets=["publish.manifests=false"])
        from rellib.graph import Step
        pre = Step(id="preflight", base="preflight", kind="builtin", title="pre", host="local", lane="local", platforms=[])
        run.steps.insert(0, pre)
        run.set_status("preflight", status="pending")
        self.pipeline.defaults["min_free_gb"] = 10 ** 9
        self.hosts["exists"] = False
        eng = self.engine(run)
        code = eng.drive(["preflight"])
        self.assertEqual(code, EXIT_PREFLIGHT)
        st = run.status("preflight")
        self.assertTrue(any("disk" in p for p in st["problems"]))
        self.assertTrue(any("release-hosts" in p or "hosts.example" in p for p in st["problems"]))

    def test_dry_run_runs_nothing(self):
        run = self.make_run(only="android", sets=["publish.manifests=false"])
        run.info["dry"] = True
        run.save_info()
        eng = Engine(run, self.pipeline, self.hosts, self.src, dry=True)
        code = eng.drive([s.id for s in run.steps])
        self.assertEqual(code, EXIT_OK)
        self.assertNotIn("build tor", self.calls())
        self.assertNotIn("publish", self.calls())
        self.assertEqual(os.listdir(run.files), [])
        log = pathlib.Path(os.path.join(run.step_dir("build-android-tor"), "log.txt")).read_text()
        self.assertIn("# run: echo build tor", log)


if __name__ == "__main__":
    unittest.main()
