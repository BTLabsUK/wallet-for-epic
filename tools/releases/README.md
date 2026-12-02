# The releases page

`build.py` renders the public releases page for BT Wallet for Epic Cash, in the landing page's
three looks (Night, Grid, Day; see below):
one big download for the browser's platform (its size, requirement, version and date beside
it, the other platforms as small links, the app itself: the desktop Overview and the phone's Home,
dark and light, from the release screen catalog), a row of facts (version, date, sizes, status),
every platform in one list (Desktop, then Mobile: the primary download, the one without Tor, the
primary file's SHA-256 as one short line that copies the whole value, with the platform's Verify
link, an Install guide fold and a Files and checksums fold), short phone install steps, Verify
downloads (a card per platform: one plain step, then a closed For advanced users fold with the
command, the Android certificate fingerprint and the signed SHA256SUMS; the hero links to it
once), and What's new: the first points of this version's changelog entry (read from
changelog/index.html in the output folder; its old app names read as the app) with the earlier
versions folded, each linking to its changelog entry. Served from the
release folder on the server, today at https://examples.btlabs.uk/epic-cash-wallets/ and
at https://epiccash.btlabs.uk/releases/ (same folder, so the page uses relative links only).

```
releases.json      the data: the current release (version, date, files: name, size, sha256); `add` replaces it
build.py           add / put / store / keep / render (see its docstring)
assets/            style.css, page.js, theme.js, fonts/ (Montserrat, JetBrains Mono NL, Geist, Geist Mono,
                   Bricolage Grotesque, Inter; all OFL), img/ (the BT Wallet lockups and favicons from
                   the brand kit, and the hero's hero-desktop*.webp / hero-phone*.webp: the catalog's
                   desktop/overview/main and the phone's Home, dark and light, phone at 640 px wide)
```

## A new release

`tools/rel` does this as its `publish-page` and `prune-downloads` steps (docs/RELEASING.md;
`publish-page` also commits `releases.json` on main, step 4).
One rule decides what the page offers and the server keeps (`build.py keep`): per slot, a
platform and its variant (with Tor, without), the newest version that has a file there. A
release that leaves a platform out (`--only android`, a Linux fix) replaces only the slots it
has files for; the others keep their earlier record, shown with its own version and date, and
their files stay in `downloads/` and in the signed `SHA256SUMS`. By hand:

1. `tools/releases/build.py add 26.10.24 /srv/wfe-release/26.10.24` (the folder with
   the files and SHA256SUMS; `--date` if not today). Checksums are recomputed and must agree.
   When the folder holds `SHA256SUMS.sig` (written by `tools/release-files.py publish`), every
   For advanced users fold under Verify downloads also shows the minisign check: then `SHA256SUMS` and
   `SHA256SUMS.sig` must be in `downloads/` on the server too. `--github` adds the Mirror
   link, only once the GitHub Release exists and logged-out visitors can open it.
2. `tools/releases/build.py render` writes the page into the page repo's `site/epic-cash/`
   (`~/code/epic-gui-wallet-progress`, or `$WFE_RELEASES_SITE`). Add the version's entry to
   `site/epic-cash/changelog/index.html` there (`id="v26.10.24"`: the page links it).
3. In the page repo: commit, then `./deploy-epic-cash.sh`. It leaves downloads/ and
   update.json alone and checks the live URLs.
4. Commit `releases.json` here.
5. Prune the server: in each slot only the newest version's files stay (`build.py keep <version>`
   over the folder's names lists them); the rest leave `downloads/` (keep anything an update
   manifest still names: update.json at examples,
   /api/v1/update.json, the mirrors' update.json and update-v2.json). Keep a local copy of
   each removed file with its checksum under `/tmp/epic-build/wfe-release-archive/<version>/`
   first. Old version URLs answering 404 is intended.

## App stores

`STORES` in build.py holds each store's badge and listing URL: Google Play on the Android row,
under the APK; the App Store on the iOS row. iOS is store-only (`STORE_ONLY`): its row has the
badge, the requirement and the version the App Store has, and no file, size, checksum, fold or
Verify card. The hero's button opens the listing on an iPhone, and iOS is in the hero's platform
list and the page description.

The App Store's version and date are in `releases.json` under `"stores"`, apart from the
releases, because Apple's review can put the store behind a release. `add` and `put` leave them
alone. When the App Store has a new version:

    tools/releases/build.py store ios 26.11.6 --date 2026-12-01
    tools/releases/build.py render

then commit and deploy as in steps 3 and 4 above. The requirement line follows the Xcode project
(`IPHONEOS_DEPLOYMENT_TARGET`, `TARGETED_DEVICE_FAMILY`: iPhone and iPad, iOS 15).

A new kind of build (a portable zip, an MSIX, a .deb, a universal APK) needs one line in
`KINDS` in build.py: the file-name pattern, its platform, its label and whether it is the
platform's primary download. A file no pattern knows still appears, under Other files.

## Rules the page keeps

- Relative links only (`downloads/…`, `changelog/`): the page is served under two hosts.
- No inline script (theme.js is external), no tracking, nothing from another host; fonts are
  self-hosted. Every download is a plain link and every fold a `<details>`: page.js only adds
  the copy buttons, the Look picker and the browser's own platform (User-Agent Client Hints,
  then the user agent): the hero's button downloads that platform's primary file and its row is
  marked This device; nothing moves. A link to #dl-<platform> or #before-<platform> picks that
  platform instead. Without JavaScript the hero's button leads to the platform list.
- The Android certificate fingerprint in `ANDROID_CERT_SHA256` is the release key's
  (`apksigner verify --print-certs`); change it only if the key changes.
- Verify downloads speaks to a beginner first: each platform's one visible line has no command
  and names no checksum app. Commands, the certificate and the signature stay inside the fold.
- The app is BT Wallet; the coin is Epic Cash. Platforms say Desktop or Mobile, never "Epic Cash
  Desktop/Mobile". BT LABS in caps. The footer keeps the independence line and "Use it within
  the law where you live." No tester group. Store names only on the store badges and in the
  iPhone install steps.
- Three looks in one style.css under `html[data-look]`: a Night, b Grid, c Day (Day follows the
  system's dark mode, like the landing page). theme.js reads the landing page's
  `localStorage['btw-look']` before the first paint (Night when none; this origin only, so
  examples.btlabs.uk keeps its own choice); page.js adds the footer's Look picker, which
  switches in place and saves the choice.
- The changelog (in the page repo) uses the same chrome: build.py's `DEFS`, `header('../')`
  and `footer('../')`, and one inline script (the trailing-slash fix and the saved look).
- The hero shows real screens, never a mock-up: after a release that changes the desktop Home
  or the phone's Home, refresh the four hero images (Pillow: WEBP quality 86 desktop as is, 84
  phone resized to 640 wide). Desktop: `desktop/overview/main` and `main-light` from
  `/tmp/epic-build/screens/latest`. Phone, since 26.11.5: the Home capture of the App Store media
  pack (iOS Simulator, demo wallet, status bar 09:41), cut out of its outline; the catalog's
  `phone/home/main` serves when no pack exists for a release. A phone image of another height
  needs its `h=` in build.py's `hero()`. The phone covers the window's lower right corner, so
  check that nothing the hero should show sits there (style.css, `.hero-art` and `.phone`).
