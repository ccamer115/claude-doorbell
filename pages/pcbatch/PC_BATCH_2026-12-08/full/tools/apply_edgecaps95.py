#!/usr/bin/env python3
# EDGECAPS_V68 #95 fold: adds the one loader line to fps/v66/desert/pelsite.gd (after the Rear95Ramp is built) and copies the package's game files.
# Idempotent (the marker EDGECAPS_V68 is checked). Refuses if the anchor line is not found exactly once. Fiction: a video game.
#   python3 apply_edgecaps95.py <game root (the folder with project.godot)> [--dry]
import sys, os, shutil, hashlib
root = sys.argv[1]; dry = '--dry' in sys.argv
here = os.path.dirname(os.path.abspath(__file__)); pkg = os.path.join(os.path.dirname(here), 'game')
p = os.path.join(root, 'fps', 'v66', 'desert', 'pelsite.gd')
src = open(p, encoding='utf-8', newline='').read()   # keep the file's own line endings (the master is CRLF)
NL = '\r\n' if '\r\n' in src else '\n'
ANCHOR = '\t\t_add_ramp95(REAR95_RAMP, "Rear95Ramp")' + NL
HOOK = '\t\tload("res://fps/v68/edgecaps/edgecaps.gd").apply(self, "pelsite95")   # EDGECAPS_V68 (edgecaps_v68): the lip ramp\'s smoothed, lifted copy (data/v68/edgecaps/pelsite95.json)' + NL
if 'EDGECAPS_V68' in src:
    print('APPLY95: pelsite.gd already has the EDGECAPS_V68 line')
else:
    n = src.count(ANCHOR)
    if n != 1:
        sys.exit('APPLY95: anchor `_add_ramp95(REAR95_RAMP, "Rear95Ramp")` found %d times in %s (want 1): not patched' % (n, p))
    src = src.replace(ANCHOR, ANCHOR + HOOK)
    if not dry:
        open(p, 'w', encoding='utf-8', newline='').write(src)
    print('APPLY95: pelsite.gd +1 line after the Rear95Ramp build')
for dp, dn, fn in os.walk(pkg):
    for f in fn:
        s = os.path.join(dp, f); rel = os.path.relpath(s, pkg); d = os.path.join(root, rel)
        if os.path.exists(d) and hashlib.sha256(open(d, 'rb').read()).digest() == hashlib.sha256(open(s, 'rb').read()).digest():
            continue
        if rel.replace('\\', '/') == 'data/v68/edgecaps/edgecaps.json' and os.path.exists(d):
            print('APPLY95: kept the existing %s (switch state)' % rel); continue
        print('APPLY95: copy %s' % rel)
        if not dry:
            os.makedirs(os.path.dirname(d), exist_ok=True); shutil.copy2(s, d)
