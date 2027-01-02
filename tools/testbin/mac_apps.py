#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0
"""Mac .app copies made by test and release builds. Piped to the Mac over ssh (python3 - ...).

  mac_apps.py test <app>     makes a built app a test copy, printed: "BT Wallet TEST.app" with no URL
                             schemes, its own bundle id and a HOME of its own however macOS starts it
                             (the data folder is <HOME>/.epic_cash_desktop), signed ad hoc again
  mac_apps.py drop <dir>...  unregisters every .app under the folders from LaunchServices and
                             deletes it: macOS would otherwise open one for a link
Never used on an app that ships.
"""
import os
import plistlib
import shutil
import subprocess
import sys

NAME = "BT Wallet TEST"
BUNDLE_ID = "uk.btlabs.btwallet.macos.test"
# in the building user's home, where no other account can plant a link to the real data folder
HOME = os.path.expanduser("~/bt-wallet-test-home")
LSREGISTER = ("/System/Library/Frameworks/CoreServices.framework/Frameworks/"
              "LaunchServices.framework/Support/lsregister")
# The test copy's main executable: sets HOME and runs the app beside it (<its own name> less
# "-test"). Info.plist's LSEnvironment cannot do it: macOS ignores HOME there.
LAUNCHER = r'''#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>
int main(int argc, char **argv) {
    char app[4096];
    int n = snprintf(app, sizeof app, "%s", argv[0]);
    if (n < 5 || n >= (int)sizeof app || strcmp(app + n - 5, "-test")) return 1;
    app[n - 5] = 0;
    if (setenv("HOME", TEST_HOME, 1) || setenv("CFFIXED_USER_HOME", TEST_HOME, 1)) return 1;
    argv[0] = app;
    execv(app, argv);
    perror(app);
    return 1;
}
'''


def sign(path):
    subprocess.run(["codesign", "--force", "--sign", "-", "--preserve-metadata=entitlements", path], check=True)


def make_test(app):
    plist = os.path.join(app, "Contents", "Info.plist")
    with open(plist, "rb") as f:
        info = plistlib.load(f)
    info.pop("CFBundleURLTypes", None)
    exe = info["CFBundleExecutable"]
    info.update(CFBundleIdentifier=BUNDLE_ID, CFBundleName=NAME, CFBundleDisplayName=NAME,
                CFBundleExecutable=exe + "-test")
    with open(plist, "wb") as f:
        plistlib.dump(info, f)
    macos = os.path.join(app, "Contents", "MacOS")
    subprocess.run(["cc", "-x", "c", f'-DTEST_HOME="{HOME}"', "-o", os.path.join(macos, exe + "-test"), "-"],
                   input=LAUNCHER.encode(), check=True)
    sign(os.path.join(macos, exe))  # no longer the bundle's main executable: signed on its own
    test = os.path.join(os.path.dirname(os.path.abspath(app)), NAME + ".app")
    os.rename(app, test)
    sign(test)
    subprocess.run(["codesign", "--verify", "--deep", "--strict", test], check=True)
    return test


def drop(roots):
    lsregister = os.environ.get("LSREGISTER", LSREGISTER)
    left = []
    for top in (os.path.expanduser(r).rstrip("/") for r in roots):
        # never a whole home or the installed apps, and nothing a link points at
        real = os.path.realpath(top)
        if not top or os.path.islink(top) or "applications" in real.lower().split(os.sep) \
                or (os.path.realpath(os.path.expanduser("~")) + os.sep).startswith(real.rstrip(os.sep) + os.sep):
            left.append(top)
            continue
        for root, dirs, _ in os.walk(top):
            for name in [d for d in dirs if d.endswith(".app")]:
                path = os.path.join(root, name)
                dirs.remove(name)
                if os.path.islink(path):
                    continue
                # fails for an app that was never registered: delete it all the same
                subprocess.run([lsregister, "-u", path], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
                shutil.rmtree(path, ignore_errors=True)
                if os.path.exists(path):
                    left.append(path)
                else:
                    print("dropped " + path)
    if left:
        sys.exit("not dropped: " + ", ".join(left))


if __name__ == "__main__":
    if len(sys.argv) == 3 and sys.argv[1] == "test":
        print(make_test(sys.argv[2]))
    elif len(sys.argv) > 2 and sys.argv[1] == "drop":
        drop(sys.argv[2:])
    else:
        sys.exit(__doc__)
