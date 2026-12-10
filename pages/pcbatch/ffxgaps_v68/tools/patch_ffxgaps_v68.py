#!/usr/bin/env python3
"""FFXGAPS_V68 patcher (Claude1, 10 Dec 2026). Fiction: a video game.
  python patch_ffxgaps_v68.py <tree> [--check]
Puts the FFX02 skinned-merge fixes into a game tree, all behind three NEW switches that stay OFF in data/v66/ffx02/ffx02.json:
  ffx02_childfollow_v68, ffx02_shearpose_v68, ffx02_crumpledark_v68   (they act only where ffx02_hullparts_v66 / a skinned merge is on)
- fps/v66/ffx02/skin_follow.gd, hull.gd: replaced whole, ONLY if the tree's file is the base this was built on (V68 fold2, sha below, line ends
  ignored). Another base = REFUSED for that file: merge by hand from tools/skin_follow.diff / hull.diff.
- FIX1 (10 Dec 05:40Z): tests/v66ffx02/probe_ffx02_wreck.gd replaced the same way (base c7946324; tools/probe_ffx02_wreck.diff).
- fps/v66/crash/hulldmg.gd: three hook lines by anchor. data/v66/ffx02/ffx02.json: the three flags, false.
- tests/v68/r4bcheck/, data/v68/r4bcheck/: the probe files copied.
--check changes nothing and says what it would do. Running it twice is safe (SAME)."""
import hashlib, os, shutil, sys

HERE = os.path.dirname(os.path.abspath(__file__))
SRC = os.path.join(os.path.dirname(HERE), "tree")
BASE = {"fps/v66/ffx02/skin_follow.gd": "de474cfaf21bdd14948f46d74d19e8cb00aec7f1587a155353566efa44983044",
        "fps/v66/ffx02/hull.gd": "c9d558b64eb8e005ea0c02cbe17a0345a5fd924f074ce3501357a73c823ac589",
        "tests/v66ffx02/probe_ffx02_wreck.gd": "c7946324031919db41417b567cd2007d48c2b1252596e237081533a6e975ec72"}   # FIX1: the wreck probe (name match, pose as drawn)
COPY = ["tests/v68/r4bcheck/probe_r4b_gaps.gd", "tests/v68/r4bcheck/probe_r4b_on.gd", "data/v68/r4bcheck/D77_GROUP_NODES.txt"]
HL = 'load("res://fps/v66/ffx02/hull.gd")'
HOOKS = [  # (name, anchor lines, new line(s), before/after)
    ("darken", ["static func _darken(m: MeshInstance3D, saved: Dictionary, kx: float) -> void:\n"],
     "\tif " + HL + ".darken(m, saved, kx):   # FFXGAPS V68 (ffx02_crumpledark_v68): a merged part darkens through the craft's overlay table\n\t\treturn\n", "after"),
    ("undarken", ["\t\t\t\tfor pr in s.saved[key].mat:\n", "\t\t\t\t\tm.set_surface_override_material(int(pr[0]), pr[1])\n"],
     "\t\t\t\t" + HL + ".undarken(m, s.saved[key])   # FFXGAPS V68\n", "after"),
    ("copy_dark", ["\t\t\tif om != null:\n", "\t\t\t\tdst.set_surface_override_material(i, om)\n"],
     "\t" + HL + ".copy_dark(src_model, model)   # FFXGAPS V68 (ffx02_crumpledark_v68): the wreck keeps the darkened merged parts\n", "after"),
]
FLAGS = ["ffx02_childfollow_v68", "ffx02_shearpose_v68", "ffx02_crumpledark_v68"]


def rd(p):
    with open(p, "rb") as f:
        b = f.read()
    return b.decode("utf-8"), (b"\r\n" in b)


def wr(p, text, crlf):
    text = text.replace("\r\n", "\n")
    if crlf:
        text = text.replace("\n", "\r\n")
    with open(p, "wb") as f:
        f.write(text.encode("utf-8"))


def sha(text):
    return hashlib.sha256(text.replace("\r\n", "\n").encode("utf-8")).hexdigest()


def main():
    if len(sys.argv) < 2:
        print(__doc__); return 2
    tree = sys.argv[1]; check = "--check" in sys.argv
    bad = 0
    for rel, base in BASE.items():
        dst = os.path.join(tree, rel); new, _ = rd(os.path.join(SRC, rel))
        if not os.path.exists(dst):
            print("REFUSED %s: not in the tree" % rel); bad += 1; continue
        cur, crlf = rd(dst)
        if sha(cur) == sha(new):
            print("SAME    %s" % rel)
        elif sha(cur) == base:
            print("%s %s (base %s)" % ("WOULD REPLACE" if check else "REPLACED", rel, base[:8]))
            if not check:
                wr(dst, new, crlf)
        else:
            print("REFUSED %s: the tree's file is %s, not the base %s: merge tools/%s.diff by hand" % (rel, sha(cur)[:8], base[:8], os.path.basename(rel)[:-3])); bad += 1
    # hulldmg hooks
    rel = "fps/v66/crash/hulldmg.gd"; dst = os.path.join(tree, rel)
    cur, crlf = rd(dst); t = cur.replace("\r\n", "\n"); done = 0
    for name, anchor, new, _ in HOOKS:
        a = "".join(anchor)
        if new in t:
            print("SAME    %s hook %s" % (rel, name)); continue
        if t.count(a) != 1:
            print("REFUSED %s hook %s: anchor found %d times (want 1)" % (rel, name, t.count(a))); bad += 1; continue
        t = t.replace(a, a + new); done += 1
        print("%s %s hook %s" % ("WOULD ADD" if check else "ADDED  ", rel, name))
    if done and not check:
        wr(dst, t, crlf)
    # flags
    rel = "data/v66/ffx02/ffx02.json"; dst = os.path.join(tree, rel)
    cur, crlf = rd(dst); t = cur.replace("\r\n", "\n"); done = 0
    for fl in FLAGS:
        if '"%s"' % fl in t:
            print("SAME    %s flag %s" % (rel, fl)); continue
        a = '"ffx02_hullparts_v66": false'
        if t.count(a) != 1:
            a = '"ffx02_hullparts_v66": true'
        if t.count(a) != 1:
            print("REFUSED %s flag %s: no ffx02_hullparts_v66 line to put it after" % (rel, fl)); bad += 1; continue
        t = t.replace(a, a + ',\n  "%s": false' % fl); done += 1
        print("%s %s flag %s (false)" % ("WOULD ADD" if check else "ADDED  ", rel, fl))
    if done and not check:
        wr(dst, t, crlf)
    for rel in COPY:
        dst = os.path.join(tree, rel); new, _ = rd(os.path.join(SRC, rel))
        if os.path.exists(dst) and sha(rd(dst)[0]) == sha(new):
            print("SAME    %s" % rel); continue
        print("%s %s" % ("WOULD COPY" if check else "COPIED ", rel))
        if not check:
            os.makedirs(os.path.dirname(dst), exist_ok=True); shutil.copyfile(os.path.join(SRC, rel), dst)
    print("FFXGAPS PATCH: %s" % ("PASS" if bad == 0 else "FAIL (%d refused)" % bad))
    return 0 if bad == 0 else 1


if __name__ == "__main__":
    sys.exit(main())
