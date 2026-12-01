#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0
"""Step `screens-diff` of tools/rel, before the publish gate: compares the release's screen
catalogue (step `screens`) with the previous release's and publishes a before | after | diff page of
what changed, so somebody looks at the screens before approving.

  screens_diff.py <version> <stage dir>
  env REL_PREVIOUS_VERSION  SCREENS_ROOT (/tmp/epic-build/screens)  REL_DRY_RUN
      SCREENS_REPORT_PUBLISH or SCREENS_PUBLISH_CONF's SCREENS_REPORT_PUBLISH= line: a command given the
      report folder and a title, printing the page's URL on its last line

Changed: in both catalogues, bytes differ and (more than 0.1% of pixels differ, or the text changed,
or the image is unreadable). New: only in this one. Gone: only in the baseline.
The page groups the changed screens: one row per distinct text edit (old lines → new lines, the
number of screens, a few before | after | diff examples), then the screens whose text is the same
(layout only), then the new ones.
Volatile: a changed screen that VOLATILE names; it differs between two renders of the same source
(random device names, link and pairing codes, live log lines), so the page lists it apart and it does
not count as changed.
Writes <stage>/report/index.html (+ img/), summary.json, summary.txt, links.json (with a url).
Exit 0: nothing changed or new, or the page is published. Exit 1: no catalogue or baseline, or
changed/new screens and no url (the publish gate stays shut until the page is published).
Standard library and Pillow only."""

import difflib
import fnmatch
import hashlib
import html
import json
import os
import re
import subprocess
import sys
from pathlib import Path

DIFF_PIXELS = 0.001
MAX_IMAGES = 400
EXAMPLES = 3  # example composites per text edit
# The screens a layout regression must never slip past; each also counts with "-light".
KEY_SCREENS = ("desktop/unlock/main", "desktop/overview/main", "desktop/send/review",
               "phone/onboarding/pin-unlock", "phone/home/main", "phone/send/review")
# Screens that differ between two renders of the same commit even on the fixed clock: device names and
# link codes are random, pairing QR codes are random, the feedback preview shows live log lines.
# Patterns match the code with any "-light" or "-<shot>" suffix.
VOLATILE = ("desktop/overview/link-first-setup*", "desktop/settings/devices-*", "phone/experimental/other-pair*",
            "phone/help/feedback-preview*", "phone/other/link-code*")


def volatile(code):
    return any(fnmatch.fnmatchcase(code, p) for p in VOLATILE)


def log(*a):
    print("screens-diff:", *a, flush=True)


def read_json(p, default=None):
    try:
        with open(p, encoding="utf-8") as f:
            return json.load(f)
    except (OSError, ValueError):
        return default


def rows_of(cat):
    p = Path(cat) / "screens.jsonl"
    if not p.is_file():
        return {}
    out = {}
    for line in p.read_text(encoding="utf-8", errors="replace").splitlines():
        try:
            r = json.loads(line)
        except ValueError:
            continue
        out[r["code"]] = r
    return out


def norm_text(texts, versions):
    out = []
    for t in texts:
        for v in versions:
            if v:
                t = t.replace(v, "<version>")
        out.append(re.sub(r"\b[0-9a-f]{9,12}\b", "<commit>", t))
    return out


def sha(p):
    h = hashlib.sha256()
    with open(p, "rb") as f:
        for b in iter(lambda: f.read(1 << 20), b""):
            h.update(b)
    return h.hexdigest()


def pixel_change(a, b):
    """Share of pixels that differ (1.0 when the sizes differ), or None when unreadable."""
    from PIL import Image, ImageChops
    try:
        ia, ib = Image.open(a).convert("RGB"), Image.open(b).convert("RGB")
    except OSError:
        return None
    if ia.size != ib.size:
        return 1.0
    d = ImageChops.difference(ia, ib).convert("L").point(lambda x: 255 if x > 24 else 0)
    return d.histogram()[255] / float(ia.size[0] * ia.size[1])


def composite(a, b, out, width=1200):
    """before | after | diff (changed pixels in red over a dimmed after)."""
    from PIL import Image, ImageChops
    ia, ib = Image.open(a).convert("RGB"), Image.open(b).convert("RGB")
    if ia.size != ib.size:
        ia = ia.resize(ib.size)
    mask = ImageChops.difference(ia, ib).convert("L").point(lambda x: 255 if x > 24 else 0)
    red = Image.new("RGB", ib.size, (255, 40, 60))
    dim = Image.blend(ib, Image.new("RGB", ib.size, (0, 0, 0)), 0.6)
    w, h = ib.size
    sheet = Image.new("RGB", (w * 3 + 16, h), (20, 20, 24))
    for i, im in enumerate((ia, ib, Image.composite(red, dim, mask))):
        sheet.paste(im, (i * (w + 8), 0))
    sheet.thumbnail((width, width))
    sheet.save(out, "JPEG", quality=80)


def thumb(src, out, size=480):
    from PIL import Image
    im = Image.open(src).convert("RGB")
    im.thumbnail((size, size))
    im.save(out, "JPEG", quality=80)


def publish_report(rep, title):
    conf = os.environ.get("SCREENS_PUBLISH_CONF", os.path.expanduser("~/.config/btlabs/screens-publish.env"))
    cmd = os.environ.get("SCREENS_REPORT_PUBLISH", "")
    if not cmd and os.path.isfile(conf):
        for line in Path(conf).read_text().splitlines():
            if line.startswith("SCREENS_REPORT_PUBLISH="):
                cmd = line.split("=", 1)[1].strip().strip('"').strip("'")
    if not cmd:
        return None
    try:
        r = subprocess.run(["bash", "-c", cmd + ' "$1" "$2"', "publish", str(rep), title],
                           capture_output=True, text=True, timeout=300)
    except (OSError, subprocess.SubprocessError) as e:
        log(f"report not published: {e}")
        return None
    last = (r.stdout.strip().splitlines() or [""])[-1].strip()
    if r.returncode or not re.match(r"https?://\S+$", last):
        log(f"report not published (exit {r.returncode}): {r.stderr.strip()[:200]}")
        return None
    return last


def plural(n, word):
    return f"{n} {word}" + ("" if n == 1 else "s")


def text_edits(old, new):
    """The edits between two screens' normalised text lines: (old lines, new lines) per changed run."""
    return [(tuple(old[i1:i2]), tuple(new[j1:j2]))
            for op, i1, i2, j1, j2 in difflib.SequenceMatcher(None, old, new, autojunk=False).get_opcodes()
            if op != "equal"]


def group_edits(changed, keys):
    """[(edit, screens)] most screens first; each edit's first EXAMPLES screens are its examples: key
    screens first, then screens not yet shown for another edit, then the most changed pixels."""
    by = {}
    for c in changed:
        for ed in dict.fromkeys(c.get("edits", ())):
            by.setdefault(ed, []).append(c)
    rows, shown = sorted(by.items(), key=lambda kv: (-len(kv[1]), kv[0])), set()
    for _, cs in rows:
        cs.sort(key=lambda c: (c["code"] not in keys, c["code"] in shown,
                               -(1.0 if c["pixels"] is None else c["pixels"]), c["code"]))
        shown.update(c["code"] for c in cs[:EXAMPLES])
    return rows


def headline(n_edits, n_text, n_layout, n_new, n_gone, n_volatile):
    return (f"{plural(n_edits, 'text edit')} on {plural(n_text, 'screen')}, {n_layout} layout-only, {n_new} new, "
            f"{n_gone} gone" + (f", {n_volatile} volatile" if n_volatile else ""))


def write_report(rep, version, base_v, rows, layout, new, gone, unstable, head):
    e = html.escape

    def cap(c):
        return e(c["code"]) + ("" if c["pixels"] is None else " · %.1f%% pixels" % (c["pixels"] * 100))

    def figs(items, caption=cap):
        return "<div class='grid'>" + "".join(
            f'<figure><img loading="lazy" src="{e(c["img"])}" alt="{e(c["code"])}"><figcaption>{caption(c)}'
            "</figcaption></figure>" for c in items if c.get("img")) + "</div>"

    def lines(t):
        return " / ".join(e(x) for x in t) if t else "<span class='mut'>(nothing)</span>"

    def all_codes(cs, label):
        return f"<details><summary>{label}</summary><p>{e(', '.join(c['code'] for c in cs))}</p></details>"

    parts = [f"""<!doctype html><html lang="en"><head><meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1"><title>Screens {e(version)} vs {e(base_v)}</title>
<style>
:root{{--bg:#111316;--fg:#e8e8ea;--mut:#9a9ca3;--card:#1b1e23;--line:#2a2e35;--del:#ff8a8a;--ins:#7ee0a0}}
:root[data-theme=light]{{--bg:#f6f6f8;--fg:#17181b;--mut:#5b5e66;--card:#fff;--line:#dcdde2;--del:#b3261e;--ins:#1b7a3d}}
body{{margin:0;background:var(--bg);color:var(--fg);font:15px/1.45 system-ui,sans-serif}}
main{{max-width:1240px;margin:0 auto;padding:12px}} h1{{font-size:19px;margin:8px 0}} h2{{font-size:17px;margin:26px 0 8px}}
h3{{font-size:15px;margin:0 0 4px}} section{{border-top:1px solid var(--line);padding:12px 0}}
.mut{{color:var(--mut)}} .grid{{display:grid;grid-template-columns:repeat(auto-fill,minmax(min(100%,340px),1fr));gap:10px}}
figure{{margin:0;background:var(--card);border:1px solid var(--line);border-radius:8px;padding:8px}} figure img{{max-width:100%}}
figcaption{{font-size:13px;color:var(--mut);overflow-wrap:anywhere}} p{{overflow-wrap:anywhere;margin:4px 0 8px}}
del{{color:var(--del)}} ins{{color:var(--ins);text-decoration:none}} summary{{cursor:pointer;color:var(--mut)}}
button{{float:right;background:var(--card);color:var(--fg);border:1px solid var(--line);border-radius:6px;padding:4px 10px}}
</style></head><body><main>
<button type="button" onclick="var r=document.documentElement;r.dataset.theme=r.dataset.theme==='light'?'dark':'light'">Light / dark</button>
<h1>Screens {e(version)} vs {e(base_v)}</h1>
<p class="mut">{e(head)}. Test renders of the release source on a fixed clock, compared with the previous
release's, before the publish gate. Each image is before · after · diff (changed pixels in red).</p>"""]
    if rows:
        parts.append(f"<h2>Text edits ({len(rows)})</h2>")
        for (old, new_t), cs in rows:
            parts.append(f"<section><h3>{plural(len(cs), 'screen')}</h3><p><del>{lines(old)}</del> → "
                         f"<ins>{lines(new_t)}</ins></p>" + figs(cs[:EXAMPLES])
                         + (all_codes(cs, f"All {len(cs)} screens") if len(cs) > EXAMPLES else "") + "</section>")
    if layout:
        parts.append(f"<h2>Layout only ({len(layout)}): same text, other pixels</h2>" + figs(layout))
        rest = [c for c in layout if not c.get("img")]
        if rest:
            parts.append(all_codes(rest, f"{len(rest)} more"))
    if new:
        parts.append(f"<h2>New ({len(new)})</h2>" + figs(new, lambda c: e(c["code"])))
        rest = [c for c in new if not c.get("img")]
        if rest:
            parts.append(all_codes(rest, f"{len(rest)} more new"))
    if gone:
        parts.append(f"<h2>Gone ({len(gone)})</h2><p>{e(', '.join(gone))}</p>")
    if unstable:
        parts.append(f"<details><summary>Volatile: {len(unstable)} screens that differ between any two renders "
                     "(random device names, link and pairing codes, live log lines); check them only when the "
                     "release changes them</summary>" + figs(unstable)
                     + f"<p>{e(', '.join(c['code'] for c in unstable if not c.get('img')))}</p></details>")
    parts.append("</main></body></html>")
    (rep / "index.html").write_text("\n".join(parts), encoding="utf-8")


def manifest_field(catalogue, key):
    """A field of a catalogue's manifest.json: "clock" (the fixed clock it was rendered with, None
    before tools/screens.sh had one) or "source" (the commit it was rendered from)."""
    try:
        return json.loads((catalogue / "manifest.json").read_text(encoding="utf-8")).get(key)
    except (OSError, ValueError, AttributeError):
        return None


def baseline_of(root, version):
    prev = os.environ.get("REL_PREVIOUS_VERSION", "")
    if prev and prev != version and (root / prev / "manifest.json").is_file():
        return prev
    latest = root / "latest"
    if latest.exists():
        name = latest.resolve().name
        if name != version and (latest / "manifest.json").is_file():
            return name
    return None


def main(argv):
    if len(argv) != 3:
        print(__doc__)
        return 2
    version, stage = argv[1], Path(argv[2])
    root = Path(os.environ.get("SCREENS_ROOT") or os.path.expanduser("/tmp/epic-build/screens"))
    base_v = baseline_of(root, version)
    log(f"compare {root / version} with {root / base_v if base_v else '(no baseline)'}")
    if os.environ.get("REL_DRY_RUN") == "1":
        log("dry run: nothing compared")
        return 0
    cand = root / version
    if not (cand / "manifest.json").is_file():
        log(f"no catalogue {cand}: step screens failed or was skipped; run `tools/rel run screens --again`")
        return 1
    if not base_v:
        log(f"no baseline catalogue (REL_PREVIOUS_VERSION={os.environ.get('REL_PREVIOUS_VERSION', '')!r}, "
            f"no usable `latest`): render it with tools/screens.sh <previous version> --src <its tag checkout>")
        return 1
    base = root / base_v
    stage.mkdir(parents=True, exist_ok=True)
    rep = stage / "report"
    (rep / "img").mkdir(parents=True, exist_ok=True)
    cur, old = rows_of(cand), rows_of(base)
    versions = (version, base_v)
    changed, new, unstable = [], [], []
    for code, row in sorted(cur.items()):
        img = cand / row.get("file", code + ".png")
        if code not in old:
            new.append({"code": code, "src": img})
            continue
        bimg = base / old[code].get("file", code + ".png")
        try:
            if sha(img) == sha(bimg):
                continue
        except OSError:
            pass
        px = pixel_change(bimg, img)
        edits = text_edits(norm_text(old[code].get("text", []), versions), norm_text(row.get("text", []), versions))
        if px is None or px > DIFF_PIXELS or edits:
            (unstable if volatile(code) else changed).append(
                {"code": code, "pixels": px, "text": bool(edits), "edits": edits, "src": img, "base": bimg})
    gone = sorted(set(old) - set(cur))
    keys = KEY_SCREENS + tuple(k + "-light" for k in KEY_SCREENS)
    changed.sort(key=lambda c: (c["code"] not in keys, -(1.0 if c["pixels"] is None else c["pixels"])))
    rows = group_edits(changed, keys)
    layout = [c for c in changed if not c["text"]]
    shown = list({id(c): c for c in [c for _, cs in rows for c in cs[:EXAMPLES]] + layout + unstable}.values())
    for i, c in enumerate(shown[:MAX_IMAGES]):
        c["img"] = f"img/c{i}.jpg"
        try:
            composite(c["base"], c["src"], rep / c["img"])
        except OSError as ex:
            log(f"{c['code']}: no composite ({ex})")
            c.pop("img")
    for i, c in enumerate(new[:MAX_IMAGES]):
        c["img"] = f"img/n{i}.jpg"
        try:
            thumb(c["src"], rep / c["img"])
        except OSError:
            c.pop("img")
    n_text = len(changed) - len(layout)
    head = headline(len(rows), n_text, len(layout), len(new), len(gone), len(unstable))
    write_report(rep, version, base_v, rows, layout, new, gone, unstable, head)
    url = publish_report(rep, f"Screens {version} vs {base_v}") if changed or new or gone else None
    codes = lambda xs: [c["code"] for c in xs]  # noqa: E731
    short = lambda t: (" / ".join(t) or "(nothing)")[:40]  # noqa: E731
    lines = [f"Screens vs {base_v}: {head}"]
    lines += ["  top edits: " + "; ".join(f"{short(o)} → {short(n)} ({len(cs)})" for (o, n), cs in rows[:3])] \
        if rows else []
    key_changed = [c for c in codes(changed) if c in keys]
    lines += ["  key screens changed: " + ", ".join(key_changed)] if key_changed else []
    lines += ["  new: " + ", ".join(codes(new)[:12]) + (" …" if len(new) > 12 else "")] if new else []
    lines += ["  gone: " + ", ".join(gone[:12]) + (" …" if len(gone) > 12 else "")] if gone else []
    lines += [f"  page: {url}"] if url else []
    clocks = (manifest_field(cand, "clock"), manifest_field(base, "clock"))
    clock = None
    if clocks[0] != clocks[1]:
        src = manifest_field(base, "source") or "its tag"
        clock = (f"{base_v} was rendered with clock {clocks[1]}, {version} with {clocks[0]}: dates and times "
                 f"differ on many screens; render {base_v} again (tools/screens.sh {base_v} --src <a checkout "
                 f"of {src}>) and run screens-diff again")
        lines += [f"  clock: {clock}"]
    summary = {"version": version, "baseline": base_v, "changed": codes(changed), "new": codes(new),
               "edits": [{"old": list(o), "new": list(n), "codes": codes(cs)} for (o, n), cs in rows],
               "text_screens": n_text, "layout": codes(layout),
               "gone": gone, "volatile": codes(unstable), "url": url, "clock": clock, "lines": lines}
    (stage / "summary.json").write_text(json.dumps(summary, indent=1), encoding="utf-8")
    (stage / "summary.txt").write_text("\n".join(lines) + "\n", encoding="utf-8")
    if url:
        (stage / "links.json").write_text(json.dumps([{"label": f"Screens {version} vs {base_v}", "url": url}]),
                                          encoding="utf-8")
    for ln in lines:
        log(ln)
    log(f"report: {rep}/index.html")
    if (changed or new) and not url:
        log("changed or new screens and the page is not published: the publish gate will not open "
            "until it is (set SCREENS_REPORT_PUBLISH, see screens-publish.env)")
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
