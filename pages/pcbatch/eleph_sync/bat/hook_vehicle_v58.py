"""EDGECAPS_V68 Elephant: the one hook line in fps/v58/vehicle_v58.gd (_build_colliders, right after toewedge_v66's build line, same indent).
usage: python -I hook_vehicle_v58.py <tree>/fps/v58/vehicle_v58.gd --check | --apply | --remove
  --check   prints HOOK present / absent / BAD (anchor found 0 or 2+ times); exit 0 present, 1 absent, 2 bad
  --apply   adds the line once (no change if present); keeps the file's line endings (CRLF stays CRLF) and encoding
  --remove  takes the line out again
Fiction: a video game. Touches only that file."""
import sys
ANCHOR = 'load("res://fps/v66/elephantfix/toewedge.gd").build(self)'
HOOK = 'load("res://fps/v68/edgecaps/edgecaps.gd").vehicle_caps(self)   # EDGECAPS_V68 (edgecaps_v68): walk-only caps at the Elephant\'s tracks and ramp (data/v68/edgecaps/vehicles_v68.json)'
path, mode = sys.argv[1], sys.argv[2]
raw = open(path, "rb").read()
nl = b"\r\n" if b"\r\n" in raw else b"\n"
lines = raw.split(nl)
anc = [i for i, l in enumerate(lines) if ANCHOR.encode() in l]
hk = [i for i, l in enumerate(lines) if b"edgecaps.gd\").vehicle_caps(self)" in l]
if len(anc) != 1 or len(hk) > 1:
    print("HOOK BAD: anchor found %d times, hook %d times in %s" % (len(anc), len(hk), path)); sys.exit(2)
a = anc[0]
indent = lines[a][:len(lines[a]) - len(lines[a].lstrip())]
present = len(hk) == 1 and hk[0] == a + 1
if mode == "--check":
    print("HOOK %s (%s)" % ("present" if present else ("BAD: hook not right after the anchor" if hk else "absent"), path))
    sys.exit(0 if present else (2 if hk else 1))
if mode == "--apply":
    if present: print("HOOK present already; no change"); sys.exit(0)
    if hk: print("HOOK BAD: hook line elsewhere; not changed"); sys.exit(2)
    lines.insert(a + 1, indent + HOOK.encode())
elif mode == "--remove":
    if not present: print("HOOK absent; no change"); sys.exit(0)
    del lines[a + 1]
else:
    print(__doc__); sys.exit(2)
open(path, "wb").write(nl.join(lines))
print("HOOK %s (%s, %s line endings)" % ("added" if mode == "--apply" else "removed", path, "CRLF" if nl == b"\r\n" else "LF"))
