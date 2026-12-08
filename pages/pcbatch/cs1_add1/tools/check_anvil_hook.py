#!/usr/bin/env python3
"""CS1 ADD1: check a tree's fps/v66/desert/anvil_layout.gd for the V68 CORNERSOCKET hook (read-only; prints a report, exit 0 = OK).
usage: python check_anvil_hook.py <path to anvil_layout.gd>
The hook line goes right after `print("ANVIL layout ", stats)` (the last line of setup). cornersocket.gd needs, at that point:
  the kit MultiMeshes built (MM_<glb>), the wall collision built (merged chunks AnvilWallChunk_* via _build_chunks, or ring bodies), the EDGECAPS_V68
  apply done (if that tree has it), and these members: position, stats["coll"], merge_on(), merge_stats, ring_bodies, _scene(glb), _tips(root, conn, gate),
  _bake(root, mis), _shown(root, n)."""
import hashlib, re, sys

p = sys.argv[1]
raw = open(p, 'rb').read()
print("file", p, "sha16", hashlib.sha256(raw).hexdigest()[:16], "CRLF" if b"\r\n" in raw else "LF", "bytes", len(raw))
t = raw.decode('utf-8', 'replace').replace('\r\n', '\n')
lines = t.split('\n')
ok = True

def func_at(i):
    for k in range(i, -1, -1):
        m = re.match(r'^(static\s+)?func\s+(\w+)', lines[k])
        if m:
            return m.group(2), k
    return None, -1

anchor = 'print("ANVIL layout ", stats)'
hits = [i for i, l in enumerate(lines) if anchor in l]
print("anchor lines:", [h + 1 for h in hits])
if len(hits) != 1:
    ok = False
    print("FAIL: the anchor must appear exactly once")
else:
    a = hits[0]
    fn, fk = func_at(a)
    print("anchor in func", fn, "(starts line %d)" % (fk + 1))
    if fn != "setup":
        ok = False
        print("FAIL: anchor not in setup")
    # nothing after the anchor in setup but blank lines / comments (so the hook sees the finished layout)
    k = a + 1
    rest = []
    while k < len(lines) and not re.match(r'^(static\s+)?func\s', lines[k]):
        if lines[k].strip() and not lines[k].strip().startswith('#') and lines[k].startswith('\t'):
            rest.append((k + 1, lines[k].strip()))
        k += 1
    print("setup lines after the anchor:", rest if rest else "none")
    if any("CORNERSOCKET" not in r[1] for r in rest):
        print("WARN: setup does more after the anchor; check none of it builds kit, collision or caps")
    body = "\n".join(lines[fk:a])
    for need, why in [("_build_chunks()", "merged wall collision built before the hook"),
                      ('edgecaps.gd").apply(', "EDGECAPS_V68 caps applied before the hook (absent = no caps in this tree: the hook skips caps)"),
                      ('MM_', "kit MultiMeshes named MM_<glb>")]:
        print("%-28s %s  (%s)" % (need, "found in setup before the anchor" if need in body else "NOT FOUND in setup before the anchor", why))
    if "cornersocket.gd\").attach(self)" in t:
        print("hook line already present at", [i + 1 for i, l in enumerate(lines) if "cornersocket.gd\").attach(self)" in l])
for sig, want in [(r'func _scene\((\w+)', 1), (r'func _tips\(([^)]*)\)', 3), (r'func _bake\(([^)]*)\)', 2), (r'func _shown\(([^)]*)\)', 2),
                  (r'static func merge_on\(', None), (r'var merge_stats', None), (r'var ring_bodies', None), (r'"coll":', None)]:
    m = re.search(sig, t)
    if not m:
        ok = False
        print("FAIL missing:", sig)
        continue
    if want is not None and m.groups():
        n = len([x for x in m.group(1).split(',') if x.strip()]) if '(' in sig else 1
        if n != want:
            ok = False
            print("FAIL arity:", sig, "has", n, "want", want)
            continue
    print("ok:", sig.replace('\\', ''))
print("RESULT:", "OK" if ok else "FAIL")
sys.exit(0 if ok else 1)
