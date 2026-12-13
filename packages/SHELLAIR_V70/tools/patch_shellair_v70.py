#!/usr/bin/env python3
"""SHELLAIR V70 patcher (shellair_v70). Fiction: a video game.
usage: patch_shellair_v70.py <tree root> [--check | --revert]
Copies files/ into the tree and makes 7 one-line edits. Each old text must occur exactly once in its file
(the patched text zero times), else nothing is written. --revert undoes the edits and deletes the 3 new files."""
import sys, os, shutil, io

SA = 'preload("res://fps/v70/shellair/shellair.gd")'
TAG = '   # V70 SHELLAIR (shellair_v70)'
EDITS = [
    ("fps/v58/vehicle_v58.gd",
     "if VehDmg.is_vehicle(col):   # V58 VEHDMG: a vehicle in the burst",
     "if VehDmg.is_vehicle(col) or %s.craft(col):%s: a craft in the burst too (off: land vehicles only)   # V58 VEHDMG: a vehicle in the burst" % (SA, TAG)),
    ("fps/v58/hog_v58.gd",
     "\t\tif VehDmg.is_vehicle(col):\n",
     "\t\tif VehDmg.is_vehicle(col) or %s.craft(col):%s: a craft in the rocket's burst too (off: land vehicles only)\n" % (SA, TAG)),
    ("fps/v66/gunlook/salvo.gd",
     "\t\tif VehDmg.is_vehicle(c):\n",
     "\t\tif VehDmg.is_vehicle(c) or %s.craft(c):%s: a craft in the rocket's burst too (off: land vehicles only)\n" % (SA, TAG)),
    ("fps/v66/vulghost/vulguns.gd",
     "\t\tif VehDmg.is_vehicle(c):\n",
     "\t\tif VehDmg.is_vehicle(c) or %s.craft(c):%s: a craft in the missile's burst too (off: land vehicles only)\n" % (SA, TAG)),
    ("fps/v58/vehdmg_v58.gd",
     'AirDmgV66.damage(game, v, dmg * (1.0 - dc / maxf(radius, 0.01)), "heavy", src)\n',
     'AirDmgV66.damage(game, v, dmg * %s.x(v) * (1.0 - dc / maxf(radius, 0.01)), "heavy", src)%s: a shell bites a craft harder (off: x1.0)\n' % (SA, TAG)),
    ("fps/v58/vehdmg_v58.gd",
     "out[c] = AirDmgV66.damage(game, c, dmg * lerpf(1.0, edge,",
     "out[c] = AirDmgV66.damage(game, c, dmg * %s.splash_x(c, src) * lerpf(1.0, edge," % SA),
    ("fps/v58/crew_v58.gd",
     '"heavy", {"team": String(c.team), "id": int(shooter.id), "label": String(gdef.get("gun", "Shell"))})\n',
     '"heavy", {"team": String(c.team), "id": int(shooter.id), "label": String(gdef.get("gun", "Shell")), "shell": true})%s: an AI tank shell (craft x in VehDmg.splash)\n' % TAG),
]
NEW = ["fps/v70/shellair/shellair.gd", "data/v70/shellair.json", "tests/v70shellair/shellair.gd"]
HERE = os.path.dirname(os.path.abspath(__file__))
FILES = os.path.join(HERE, "..", "files")


def rd(p):
    with io.open(p, "r", encoding="utf-8", newline="") as f:
        return f.read()


def wr(p, s):
    with io.open(p, "w", encoding="utf-8", newline="") as f:
        f.write(s)


def norm(s, crlf):
    return s.replace("\n", "\r\n") if crlf else s


def main():
    if len(sys.argv) < 2:
        print(__doc__); return 2
    root = sys.argv[1]; mode = sys.argv[2] if len(sys.argv) > 2 else "apply"
    texts = {}; bad = []
    for f, old, new in EDITS:
        p = os.path.join(root, f)
        if not os.path.exists(p):
            bad.append("missing " + f); continue
        s = texts.get(f) or rd(p); texts[f] = s
        crlf = "\r\n" in s
        a, b = (norm(old, crlf), norm(new, crlf)) if mode != "--revert" else (norm(new, crlf), norm(old, crlf))
        n = s.count(a); done = s.count(b)
        if n != 1 or done != 0:
            bad.append("%s: want 1 x old, 0 x new; found %d / %d" % (f, n, done)); continue
        texts[f] = s.replace(a, b)
    if bad:
        print("SHELLAIR_V70 %s: NOTHING WRITTEN\n  " % ("REVERT" if mode == "--revert" else "APPLY") + "\n  ".join(bad)); return 1
    if mode == "--check":
        print("SHELLAIR_V70 CHECK OK: 7 edits apply cleanly"); return 0
    for f, s in texts.items():
        wr(os.path.join(root, f), s)
    for n in NEW:
        dst = os.path.join(root, n)
        if mode == "--revert":
            if os.path.exists(dst): os.remove(dst)
            d = os.path.dirname(dst)
            while d != root and os.path.isdir(d) and not os.listdir(d):
                os.rmdir(d); d = os.path.dirname(d)
        else:
            os.makedirs(os.path.dirname(dst), exist_ok=True); shutil.copyfile(os.path.join(FILES, n), dst)
    print("SHELLAIR_V70 %s OK: 7 edits, 3 files" % ("REVERTED" if mode == "--revert" else "APPLIED")); return 0


if __name__ == "__main__":
    sys.exit(main())
