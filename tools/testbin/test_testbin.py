# SPDX-License-Identifier: Apache-2.0
"""Unit tests of the Mac kinds (macos, ios-sim) of testbin.py. Run: python3 -m unittest discover
-s tools/testbin -p 'test_testbin.py'. No ssh, no build: the Mac calls are replaced."""
import importlib.util
import os
import plistlib
import subprocess
import sys
import tempfile
import unittest
from pathlib import Path
from unittest import mock

spec = importlib.util.spec_from_file_location("testbin", Path(__file__).with_name("testbin.py"))
tb = importlib.util.module_from_spec(spec)
spec.loader.exec_module(tb)
sys.path.insert(0, str(Path(__file__).parent))
import mac_apps  # noqa: E402

SHA = "a" * 40
LEPIC = "b" * 40


class Done:
    def __init__(self, rc=0, out=""):
        self.returncode, self.stdout, self.stderr = rc, out, ""


class MacKinds(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.store = Path(self.tmp.name)
        p = mock.patch.object(tb, "STORE", self.store)
        p.start()
        self.addCleanup(p.stop)
        self.addCleanup(self.tmp.cleanup)
        self.entry = tb.entry_dir(SHA, LEPIC)

    def test_file_names_carry_the_commit(self):
        self.assertEqual(tb.artifact_path(self.entry, "tor", "macos").name,
                         "bt-wallet-aaaaaaaaaaaa-tor-macos.tar")
        self.assertEqual(tb.artifact_path(self.entry, "notor", "macos").name,
                         "bt-wallet-aaaaaaaaaaaa-notor-macos.tar")
        self.assertEqual(tb.artifact_path(self.entry, "notor", "ios-sim").name,
                         "bt-wallet-aaaaaaaaaaaa-notor-ios-simulator.zip")

    def test_linux_and_apk_paths_unchanged(self):
        self.assertEqual(tb.artifact_path(self.entry, "tor", "linux"), self.entry / "tor" / "linux")
        self.assertEqual(tb.artifact_path(self.entry, "tor", "apk"), self.entry / "tor" / "app-debug.apk")

    def test_ios_sim_is_notor_only(self):
        a = mock.Mock(what="ios-sim", variant="tor", commit=SHA, no_build=True)
        with mock.patch.object(tb, "resolve", return_value=(SHA, LEPIC, "")), \
                mock.patch.object(tb, "repo_of", return_value=Path(".")):
            with self.assertRaises(SystemExit) as e:
                tb.cmd_get(a)
        self.assertIn("without Tor only", str(e.exception))

    def test_get_default_variants(self):
        for what, variant in (("macos", "tor"), ("ios-sim", "notor")):
            a = mock.Mock(what=what, variant=None, commit=SHA, no_build=True)
            with mock.patch.object(tb, "resolve", return_value=(SHA, LEPIC, "")), \
                    mock.patch.object(tb, "repo_of", return_value=Path(".")):
                with self.assertRaises(SystemExit) as e:
                    tb.cmd_get(a)
            self.assertIn(f"({variant})", str(e.exception))

    def test_build_mac_stores_the_artifact_and_manifest(self):
        calls = []

        def fake_ssh(script, **kw):
            calls.append(script)
            if script.startswith("python3 "):
                self.assertIs(kw["stdout"], sys.stderr)
            if script.startswith("tar "):
                self.assertIn("'BT Wallet TEST.app'", script)
                kw["stdout"].write(b"TARDATA")
            return Done(0, "/Users/bt/x/y-ios-simulator.zip\n")

        def fake_scp(cmd, **kw):
            Path(cmd[-1]).write_bytes(b"ZIPDATA")
            return Done(0)

        with mock.patch.object(tb, "mac_ssh", fake_ssh), mock.patch.object(tb, "sh", lambda c, **k: Done(0)), \
                mock.patch.object(tb, "push_lepic"), mock.patch.object(tb, "prune"), \
                mock.patch.object(tb, "free_gb", return_value=100), \
                mock.patch.object(tb, "git", return_value="subject"), \
                mock.patch.object(tb.subprocess, "run", fake_scp):
            tb.build_mac(SHA, LEPIC, "", "tor", "macos")
            tb.build_mac(SHA, LEPIC, "", "notor", "ios-sim")
        self.assertTrue(tb.have(self.entry, "tor", "macos"))
        self.assertTrue(tb.have(self.entry, "notor", "ios-sim"))
        self.assertEqual(tb.artifact_path(self.entry, "tor", "macos").read_bytes(), b"TARDATA")
        # made a test app before it is fetched; every build ends by dropping its apps
        kinds = [c.split()[0] if "build-apple.sh" not in c else "build" for c in calls
                 if not c.startswith("ls ")]
        self.assertEqual(kinds, ["build", "python3", "tar", "python3", "build", "python3"])
        self.assertTrue(calls[1].startswith('python3 - test "'))
        for c in (calls[3], calls[-1]):
            self.assertIn("python3 - drop ~/wfe-wt/testbin/app/build ", c)
            self.assertIn(' && rm -rf "$HOME/wfe-wt/testbin-out/', c)
        build = [c for c in calls if "build-apple.sh" in c]
        self.assertIn("macos", build[0])
        self.assertNotIn("WFE_TOR=0", build[0])
        self.assertIn("WFE_TOR=0 ", build[1])
        self.assertIn("ios-sim", build[1])
        for c in build:
            self.assertIn("lockf -k ~/.wfe-mac-build.lock", c)
            self.assertIn(f"--detach {SHA}", c)

    def test_a_failed_mac_build_stores_nothing(self):
        calls = []
        with mock.patch.object(tb, "mac_ssh", lambda s, **k: calls.append(s) or Done(3)), \
                mock.patch.object(tb, "sh", lambda c, **k: Done(0)), \
                mock.patch.object(tb, "push_lepic"), mock.patch.object(tb, "prune"), \
                mock.patch.object(tb, "free_gb", return_value=100):
            with self.assertRaises(SystemExit):
                tb.build_mac(SHA, LEPIC, "", "tor", "macos")
        self.assertFalse(tb.have(self.entry, "tor", "macos"))
        self.assertTrue(calls[-1].startswith("python3 - drop "), calls)

    def test_a_mac_tar_from_before_the_test_identity_is_built_again(self):
        tar = tb.artifact_path(self.entry, "tor", "macos")
        tar.parent.mkdir(parents=True)
        tar.write_bytes(b"x")
        tb.write_manifest(self.entry, {"artifacts": {"tor/macos": {}}})
        self.assertFalse(tb.have(self.entry, "tor", "macos"))

    def test_refresh_without_the_option_builds_no_mac_kind(self):
        a = mock.Mock(with_mac=False)
        entry = self.entry
        with mock.patch.object(tb, "paused", return_value=None), mock.patch.object(tb, "rel_busy", return_value=[]), \
                mock.patch.object(tb, "resolve", return_value=(SHA, LEPIC, "")), \
                mock.patch.object(tb, "have", return_value=True), \
                mock.patch.object(tb, "latest_target", return_value=entry.resolve()), \
                mock.patch.object(tb, "build_mac") as bm:
            tb.cmd_refresh(a)
        bm.assert_not_called()


class MacApps(unittest.TestCase):
    """mac_apps.py with a stand-in for codesign and lsregister; the launcher is really compiled."""

    def setUp(self):
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.tmp = Path(tmp.name)
        self.calls = self.tmp / "calls"
        bin_dir = self.tmp / "bin"
        bin_dir.mkdir()
        for name in ("codesign", "lsregister"):
            self.script(bin_dir / name, f'echo "{name} $*" >> "{self.calls}"')
        p = mock.patch.dict(os.environ, {"PATH": f"{bin_dir}:{os.environ['PATH']}",
                                         "LSREGISTER": str(bin_dir / "lsregister")})
        p.start()
        self.addCleanup(p.stop)

    def script(self, path, body):
        path.write_text(f"#!/bin/sh\n{body}\n")
        path.chmod(0o755)

    def app(self, where):
        app = self.tmp / where / "BT Wallet.app"
        (app / "Contents" / "MacOS").mkdir(parents=True)
        self.script(app / "Contents" / "MacOS" / "btwallet", 'echo "$HOME $CFFIXED_USER_HOME $1"')
        with open(app / "Contents" / "Info.plist", "wb") as f:
            plistlib.dump({"CFBundleExecutable": "btwallet", "CFBundleName": "BT Wallet",
                           "CFBundleIdentifier": "uk.btlabs.btwallet.macos",
                           "CFBundleURLTypes": [{"CFBundleURLSchemes": ["epic", "epiccash", "epic-signin"]}]}, f)
        return app

    def test_a_test_app_has_no_schemes_its_own_identity_and_home(self):
        app = self.app("out")
        test = Path(mac_apps.make_test(str(app)))
        self.assertEqual(test.name, "BT Wallet TEST.app")
        self.assertFalse(app.exists())
        with open(test / "Contents" / "Info.plist", "rb") as f:
            info = plistlib.load(f)
        self.assertNotIn("CFBundleURLTypes", info)
        self.assertEqual(info["CFBundleIdentifier"], "uk.btlabs.btwallet.macos.test")
        self.assertEqual((info["CFBundleName"], info["CFBundleDisplayName"]), ("BT Wallet TEST",) * 2)
        launcher = test / "Contents" / "MacOS" / info["CFBundleExecutable"]
        ran = subprocess.run([str(launcher), "arg"], capture_output=True, text=True,
                             env={"HOME": "/home/real", "PATH": "/usr/bin:/bin"}, check=True)
        self.assertEqual(ran.stdout, f"{mac_apps.HOME} {mac_apps.HOME} arg\n")
        signed = [c for c in self.calls.read_text().splitlines() if "--sign" in c]
        self.assertTrue(signed[0].endswith("Contents/MacOS/btwallet"), signed)  # inside first
        self.assertTrue(signed[1].endswith("BT Wallet TEST.app"), signed)

    def test_drop_unregisters_and_deletes_every_app_and_nothing_else(self):
        apps = [self.app("job/src/app/build"), self.app("job/out")]
        kept = self.app("elsewhere")
        (self.tmp / "job" / "out" / "x.dmg").write_text("dmg")
        os.symlink(kept, self.tmp / "job" / "out" / "link.app")
        mac_apps.drop([str(self.tmp / "job"), str(self.tmp / "missing")])
        self.assertEqual([a.exists() for a in apps], [False, False])
        self.assertTrue(kept.exists())
        self.assertTrue((self.tmp / "job" / "out" / "x.dmg").exists())
        self.assertEqual(sorted(self.calls.read_text().splitlines()), sorted(f"lsregister -u {a}" for a in apps))


    def test_drop_refuses_a_home_or_a_linked_root(self):
        app = self.app("home/x")
        os.symlink(self.tmp / "home" / "x", self.tmp / "link")
        # os.walk stands in: a guard that lets one through must fail here, not delete
        with mock.patch.dict(os.environ, {"HOME": str(self.tmp / "home")}), \
                mock.patch.object(mac_apps.os, "walk", side_effect=AssertionError("not refused")):
            for root in ("~", str(self.tmp), "/", str(self.tmp / "link"), str(self.tmp / "link") + "/",
                         "/Applications", "/applications/Utilities", "~/Applications", ""):
                with self.assertRaises(SystemExit):
                    mac_apps.drop([root])
        self.assertTrue(app.exists())


class Install(unittest.TestCase):
    def test_the_installed_copy_finds_mac_apps(self):
        with tempfile.TemporaryDirectory() as home:
            bin_dir = Path(home) / "bin"
            bin_dir.mkdir()
            (bin_dir / "systemctl").write_text("#!/bin/sh\n")
            (bin_dir / "systemctl").chmod(0o755)
            env = dict(os.environ, HOME=home, TESTBIN_NO_TIMER="1", PATH=f"{bin_dir}:{os.environ['PATH']}")
            subprocess.run(["bash", str(Path(__file__).with_name("install.sh"))], env=env, check=True,
                           capture_output=True)
            seen = subprocess.run([sys.executable, "-B", "-c", "import runpy, sys\n"
                                   "print(runpy.run_path(sys.argv[1])['MAC_APPS'].is_file())",
                                   f"{home}/.local/bin/wfe-testbin"], env=env, capture_output=True, text=True,
                                  check=True)
            self.assertEqual(seen.stdout.strip(), "True")


class ReleaseKeepsItsIdentity(unittest.TestCase):
    def test_no_release_path_makes_a_test_app(self):
        tools = Path(__file__).parents[1]
        for f in (tools / "build-apple.sh", tools.parent / "release" / "pipeline.toml",
                  tools / "rellib" / "steps" / "apple-remote.sh"):
            text = f.read_text()
            self.assertNotIn('mac_apps.py" test', text, f)
            self.assertNotIn("- test ", text, f)


if __name__ == "__main__":
    unittest.main()
