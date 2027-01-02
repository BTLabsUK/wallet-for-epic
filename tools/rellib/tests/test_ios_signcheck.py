# SPDX-License-Identifier: Apache-2.0
"""G1 tries the iOS signing on the Mac before anything is built. apple-remote.sh is replaced by a
stub; build-apple.sh's own ios-signcheck needs Xcode and is run there."""
import os
import stat
import subprocess
from unittest import mock

from support import Base
from rellib import builtins, engine

STUB = """#!/bin/bash
job="$5" repo="$8"
echo "$APPLE_REMOTE_CMD" > "$STUB_OUT"
git -C "$job/wfe.git" rev-list signcheck >> "$STUB_OUT" || exit 9
if [ -n "$STUB_FAIL" ]; then echo 'error: Signing for "Runner" requires a development team.' >&2; exit 1; fi
"""


class IosSigningCheckTest(Base):
    def setUp(self):
        super().setUp()
        self.repo = os.path.join(self.tmp, "repo")
        subprocess.run(["git", "init", "-q", self.repo], check=True)
        for text in ("one", "two"):
            self.git("-c", "user.name=t", "-c", "user.email=t@example.invalid", "commit", "-q", "--allow-empty", "-m", text)
        self.stub = os.path.join(self.tmp, "apple-remote-stub.sh")
        with open(self.stub, "w") as f:
            f.write(STUB)
        os.chmod(self.stub, os.stat(self.stub).st_mode | stat.S_IEXEC)
        with open(os.path.join(self.tmp, "ssh"), "w") as f:
            f.write('#!/bin/sh\necho "ssh $*" >> "$STUB_OUT"\n')
        os.chmod(os.path.join(self.tmp, "ssh"), 0o755)
        self.out = os.path.join(self.tmp, "stub.txt")

    def git(self, *args):
        return subprocess.run(["git", "-C", self.repo, *args], check=True, capture_output=True, text=True).stdout

    def check(self, auto=("ios-check",), signed=True, fail=""):
        info = {"commit": self.git("rev-parse", "HEAD").strip(), "version": "26.10.25",
                "scope": {"apple": {"signed": signed}}}
        eng = mock.Mock(info=info, dry=False, repo=self.repo, spawn_env=lambda e: e,
                        hosts={"host": {"apple": {"ssh": "mac", "auto": list(auto)}}})
        good, problems = [], []
        with mock.patch.object(engine, "APPLE_REMOTE", self.stub), \
                mock.patch.dict(os.environ, {"STUB_OUT": self.out, "STUB_FAIL": fail}):
            os.environ["PATH"] = self.tmp + os.pathsep + os.environ["PATH"]  # the stub ssh
            builtins.ios_signing_check(eng, good.append, problems.append, lambda *a: None)
        return good, problems

    def test_a_signing_fault_on_the_mac_fails_preflight(self):
        good, problems = self.check(fail="1")
        self.assertEqual(good, [])
        self.assertIn("requires a development team", problems[0])

    def test_accepted_signing_passes_and_leaves_no_ref(self):
        good, problems = self.check()
        self.assertEqual(problems, [])
        self.assertEqual(len(good), 1)
        with open(self.out) as f:
            ran = f.read().splitlines()
        self.assertIn("tools/build-apple.sh ios-signcheck", ran[0])
        self.assertEqual(len(ran), 3)  # the command, the one commit, the removal
        self.assertIn('rm -rf -- "$HOME/rel-jobs/signcheck-', ran[2])
        self.assertEqual(self.git("for-each-ref", "refs/rel").strip(), "")

    def test_nothing_runs_where_the_mac_does_not_run_ios_check(self):
        self.assertEqual(self.check(auto=()), ([], []))
        self.assertEqual(self.check(signed=False), ([], []))
        self.assertFalse(os.path.exists(self.out))
