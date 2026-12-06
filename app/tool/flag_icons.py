#!/usr/bin/env python3
"""Regenerates assets/flags/: the flag pictures of the currency marks and the language pickers.

  assets/flags/<code>.svg          one per flag already in the folder, plus any code given
  assets/flags/LICENSE-flag-icons.txt  the source's licence notice (MIT)

Source: lipis/flag-icons, flags/4x3/ at the commit pinned below (tag v7.6.0), MIT. Each download
is checked against tool/flag_icons.sha256 before use; a file whose hash differs stops the run.

flutter_svg does not draw <use> reliably (the EU flag's stars came out as nothing), so every
<use> is replaced by a copy of what it points at, inside a <g> that carries the <use>'s own
transform, x/y and paint. It draws no <marker> at all (the US stars), so a marker becomes a
copy of its drawing at each vertex it marks. The definitions nothing points at any more are dropped, with ids
nobody refers to and the whitespace between elements. Numbers are written as they come: no
rounding, since flag-icons draws stars and emblems on unit-sized paths scaled up many times.
test/rates/currency_mark_test.dart checks that no flag holds a <use> and that every flag parses
with flutter_svg's parser, warnings as errors.

Python 3 only, no packages. Run from app/:
  python3 tool/flag_icons.py [code ...]   refresh every flag in the folder, and add [code ...]
  --update-checksums                     write tool/flag_icons.sha256 from the downloads
Downloads are cached in $TMPDIR/flag-icons-<commit>/.
"""
import concurrent.futures
import copy
import hashlib
import os
import re
import sys
import urllib.request
import xml.etree.ElementTree as ET

REPO = 'lipis/flag-icons'
COMMIT = '0d8909b00aa8418802a5abf2afa82356b129a7ef'  # tag v7.6.0
RAW = f'https://raw.githubusercontent.com/{REPO}/{COMMIT}/'
SUMS = 'tool/flag_icons.sha256'
OUT = 'assets/flags'
LICENSE_OUT = f'{OUT}/LICENSE-flag-icons.txt'
CACHE = os.path.join(os.environ.get('TMPDIR', '/tmp'), f'flag-icons-{COMMIT[:12]}')

SVG = 'http://www.w3.org/2000/svg'
XLINK = 'http://www.w3.org/1999/xlink'
HREF = f'{{{XLINK}}}href'
ET.register_namespace('', SVG)
ET.register_namespace('xlink', XLINK)


def fetch(path):
    local = os.path.join(CACHE, path.replace('/', '_'))
    if not os.path.exists(local):
        data = urllib.request.urlopen(RAW + path, timeout=60).read()
        with open(local + '.part', 'wb') as f:
            f.write(data)
        os.replace(local + '.part', local)
    with open(local, 'rb') as f:
        return f.read()


def href(el):
    return el.get(HREF) or el.get('href')


def inline_uses(root):
    """Every <use> becomes a <g> holding a copy of its target, its own uses inlined in turn."""
    by_id = {el.get('id'): el for el in root.iter() if el.get('id')}

    def expand(el, seen):
        for i, child in enumerate(list(el)):
            if child.tag == f'{{{SVG}}}use':
                ref = href(child)
                assert ref and ref.startswith('#'), f'use without a local target: {ref!r}'
                target = by_id[ref[1:]]
                assert ref not in seen, f'use loop through {ref}'
                assert target.tag not in (f'{{{SVG}}}symbol', f'{{{SVG}}}svg'), \
                    f'use of a {target.tag}: needs viewport handling'
                g = ET.Element(f'{{{SVG}}}g')
                for k, v in child.attrib.items():
                    if k not in (HREF, 'href', 'x', 'y', 'width', 'height', 'id'):
                        g.set(k, v)
                x, y = child.get('x', '0'), child.get('y', '0')
                if float(x) or float(y):
                    shift = f'translate({x} {y})'
                    g.set('transform', (g.get('transform', '') + shift) if g.get('transform') else shift)
                inner = copy.deepcopy(target)
                for e in inner.iter():
                    e.attrib.pop('id', None)
                g.append(inner)
                expand(g, seen | {ref})
                g.tail = child.tail
                el.remove(child)
                el.insert(i, g)
            else:
                expand(child, seen)

    expand(root, frozenset())


def vertices(d):
    """The vertices of path data made only of straight lines (M, L, H, V, Z), absolute."""
    tokens = re.findall(r'[MmLlHhVvZz]|[-+]?(?:\d+\.?\d*|\.\d+)(?:[eE][-+]?\d+)?', d)
    assert not re.sub(r'[MmLlHhVvZz\s,]|[-+]?(?:\d+\.?\d*|\.\d+)(?:[eE][-+]?\d+)?', '', d), \
        f'marker on a path with curves: {d[:40]!r}'
    out, x, y, start, cmd, i = [], 0.0, 0.0, (0.0, 0.0), None, 0
    while i < len(tokens):
        t = tokens[i]
        if t.isalpha():
            cmd = t
            i += 1
            if t in 'Zz':
                x, y = start
                out.append((x, y))
            continue
        rel = cmd.islower()
        c = cmd.lower()
        if c in 'ml':
            dx, dy = float(tokens[i]), float(tokens[i + 1])
            i += 2
            x, y = (x + dx, y + dy) if rel else (dx, dy)
            if c == 'm':
                start = (x, y)
                cmd = 'l' if rel else 'L'  # pairs after a moveto are linetos
        elif c == 'h':
            x = x + float(tokens[i]) if rel else float(tokens[i])
            i += 1
        elif c == 'v':
            y = y + float(tokens[i]) if rel else float(tokens[i])
            i += 1
        out.append((x, y))
    return out


def expand_markers(root):
    """A path's marker-mid becomes a copy of the marker's drawing at each of its middle
    vertices. Only what the flags use: no viewBox, no orient, markers on one subpath."""
    by_id = {el.get('id'): el for el in root.iter() if el.get('id')}
    for parent in list(root.iter()):
        for i, el in enumerate(list(parent)):
            ref = el.get('marker-mid')
            if not ref:
                continue
            assert not el.get('marker-start') and not el.get('marker-end') and not el.get('marker')
            marker = by_id[re.fullmatch(r'url\(#([^)]+)\)', ref).group(1)]
            assert not marker.get('viewBox') and marker.get('orient', '0') == '0', 'marker form'
            assert marker.get('markerUnits', 'strokeWidth') == 'strokeWidth'
            scale = float(el.get('stroke-width', '1')) if el.get('stroke', 'none') != 'none' else 1.0
            ref_x, ref_y = float(marker.get('refX', '0')), float(marker.get('refY', '0'))
            g = ET.Element(f'{{{SVG}}}g')
            if el.get('transform'):
                g.set('transform', el.get('transform'))
            for x, y in vertices(el.get('d'))[1:-1]:
                at = ET.SubElement(g, f'{{{SVG}}}g')
                t = f'translate({x:g} {y:g})'
                if scale != 1:
                    t += f'scale({scale:g})'
                if ref_x or ref_y:
                    t += f'translate({-ref_x:g} {-ref_y:g})'
                at.set('transform', t)
                for child in marker:
                    at.append(copy.deepcopy(child))
            del el.attrib['marker-mid']
            if el.get('fill') == 'none' and el.get('stroke', 'none') == 'none':
                parent.remove(el)  # the path only carried the markers
                parent.insert(i, g)
            else:
                parent.insert(i + 1, g)
            break
    for parent in list(root.iter()):
        for child in list(parent):
            if child.tag == f'{{{SVG}}}marker':
                parent.remove(child)


def referenced_ids(root):
    refs = set()
    for el in root.iter():
        for k, v in el.attrib.items():
            refs.update(re.findall(r'url\(#([^)]+)\)', v))
            if k in (HREF, 'href') and v.startswith('#'):
                refs.add(v[1:])
    return refs


def flatten(raw):
    root = ET.fromstring(raw)
    inline_uses(root)
    expand_markers(root)
    # Definitions nothing points at any more go; then ids nobody refers to.
    while True:
        refs = referenced_ids(root)
        gone = [(defs, el) for defs in root.iter(f'{{{SVG}}}defs') for el in list(defs)
                if el.get('id') not in refs]
        if not gone:
            break
        for defs, el in gone:
            defs.remove(el)
    for parent in list(root.iter()):
        for child in list(parent):
            if child.tag == f'{{{SVG}}}defs' and len(child) == 0:
                parent.remove(child)
    refs = referenced_ids(root)
    for el in root.iter():
        if el.get('id') is not None and el.get('id') not in refs:
            del el.attrib['id']
        el.text = el.text.strip() or None if el.text else None
        el.tail = None
    # The wrappers the inlining leaves: a <g> with no attributes hands its children to its
    # parent, and a <g> with only a transform and one child hands the transform to that child.
    changed = True
    while changed:
        changed = False
        for parent in list(root.iter()):
            for i, child in enumerate(list(parent)):
                if child.tag != f'{{{SVG}}}g':
                    continue
                # The wrapper is emptied as it goes, so the walk never reaches its children twice.
                if not child.attrib:
                    parent.remove(child)
                    for j, grandchild in enumerate(list(child)):
                        child.remove(grandchild)
                        parent.insert(i + j, grandchild)
                elif set(child.attrib) == {'transform'} and len(child) == 1:
                    only = child[0]
                    child.remove(only)
                    own = only.get('transform')
                    only.set('transform', child.get('transform') + (own if own else ''))
                    parent.remove(child)
                    parent.insert(i, only)
                else:
                    continue
                changed = True
                break
    out = ET.tostring(root, encoding='unicode', short_empty_elements=True).replace(' />', '/>')
    if 'xlink:' not in out:
        out = out.replace(f' xmlns:xlink="{XLINK}"', '')
    assert '<use' not in out and '<marker' not in out
    return out + '\n'


def main():
    args = sys.argv[1:]
    update = '--update-checksums' in args
    extra = [a.lower() for a in args if not a.startswith('-')]
    os.makedirs(CACHE, exist_ok=True)
    codes = sorted({f[:-4] for f in os.listdir(OUT) if f.endswith('.svg')} | set(extra))
    paths = ['LICENSE'] + [f'flags/4x3/{c}.svg' for c in codes]
    with concurrent.futures.ThreadPoolExecutor(8) as pool:
        data = dict(zip(paths, pool.map(fetch, paths)))
    sums = {p: hashlib.sha256(b).hexdigest() for p, b in data.items()}
    want = {}
    if os.path.exists(SUMS):
        for line in open(SUMS):
            if line.strip() and not line.startswith('#'):
                h, p = line.split()
                want[p] = h
    if update:
        want.update(sums)
        with open(SUMS, 'w') as f:
            f.write(f'# sha256 of the flag-icons sources at {REPO}@{COMMIT} (tool/flag_icons.py)\n')
            for p in sorted(want, key=lambda p: (p != 'LICENSE', p)):
                f.write(f'{want[p]}  {p}\n')
    bad = [p for p in paths if want.get(p) != sums[p]]
    if bad:
        sys.exit(f'checksum mismatch or missing: {bad[:5]} ({len(bad)} files)')

    total = 0
    for c in codes:
        svg = flatten(data[f'flags/4x3/{c}.svg'])
        with open(f'{OUT}/{c}.svg', 'w', encoding='utf-8') as f:
            f.write(svg)
        total += len(svg.encode())
    with open(LICENSE_OUT, 'wb') as f:
        f.write(data['LICENSE'])
    raw = sum(len(data[f'flags/4x3/{c}.svg']) for c in codes)
    print(f'{len(codes)} flags: {raw // 1024} KB of source, {total // 1024} KB written to {OUT}/')


if __name__ == '__main__':
    main()
