#!/usr/bin/env python3
"""V70 WRECKDIG (wreckdig_v70) patcher for fps/v66/crash/mgr.gd. Fiction: a video game.

usage: python patch_wreckdig_v70.py <tree> [--check | --revert]
  (no flag)  apply: copies files/ into the tree, then edits mgr.gd (keeps mgr.gd.wreckdig_v70.bak for --revert)
  --check    report whether every anchor is found exactly as expected; changes nothing
  --revert   restores mgr.gd from the .bak and removes the copied files

Every edit only wraps an existing number read in WD.n / WD.nc (which return that same number when the switch is off) or inserts one
call line that returns at once when the switch is off, so OFF = today's crash manager exactly.
"""
import os
import shutil
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
FILES = os.path.join(os.path.dirname(HERE), "files")
REL = "fps/v66/crash/mgr.gd"
TAG = "   # V70 WRECKDIG (wreckdig_v70)"
NEW_FILES = ["fps/v70/wreckdig/wreckdig.gd", "data/v70/wreckdig.json", "tests/v70wreckdig/test_wreckdig.gd", "tests/v70wreckdig/stub_model.tscn"]

# (old substring, new substring, expected count). Applied in order on the whole text.
SUBS = [
    ('const HullDmg := preload("res://fps/v66/crash/hulldmg.gd")\n',
     'const HullDmg := preload("res://fps/v66/crash/hulldmg.gd")\n'
     'const WD := preload("res://fps/v70/wreckdig/wreckdig.gd")' + TAG + ': shot-down hulls dig in, no bounce (off: every read returns crash.json\'s number)\n', 1),
    # disabled craft touchdown skid (AI only): the first skip and the skip count
    ('float(_cfg("touchdown", "skip_k", 0.45))', 'WD.nc(self, c, "skip_k", float(_cfg("touchdown", "skip_k", 0.45)))', 1),
    ('float(_cfg("touchdown", "skips_max", 2))', 'WD.nc(self, c, "skips_max", float(_cfg("touchdown", "skips_max", 2)))', 1),
    ('float(_cfg("touchdown", "skip_k2", 0.3))', 'WD.nc(self, c, "skip_k2", float(_cfg("touchdown", "skip_k2", 0.3)))', 1),
    ('float(_cfg("touchdown", "wob_roll_deg_hard" if hard else "wob_roll_deg_belly", 0.0))',
     'WD.nc(self, c, "wob_roll_deg_hard" if hard else "wob_roll_deg_belly", float(_cfg("touchdown", "wob_roll_deg_hard" if hard else "wob_roll_deg_belly", 0.0)))', 1),
    ('float(_cfg("touchdown", "slam_pitch_deg_hard" if hard else "slam_pitch_deg_belly", 0.0))',
     'WD.nc(self, c, "slam_pitch_deg_hard" if hard else "slam_pitch_deg_belly", float(_cfg("touchdown", "slam_pitch_deg_hard" if hard else "slam_pitch_deg_belly", 0.0)))', 1),
    # the wreck remembers its craft's class
    ('\twrecks.append(e)\n', '\twrecks.append(e)\n\tWD.tag(e, c)' + TAG + ': the hull keeps its size class (off: nothing)\n', 1),
    # destroyed hull: speed carried, the throw-up, the cap, tumble/cartwheel, spin
    ('float(_cfg("roll", "fatal_keep", 0.75))', 'WD.n(e, "fatal_keep", float(_cfg("roll", "fatal_keep", 0.75)))', 1),
    ('float(_cfg("roll", "fatal_hop", 0.35))', 'WD.n(e, "fatal_hop", float(_cfg("roll", "fatal_hop", 0.35)))', 1),
    ('float(_cfg("roll", "max_mps", 55.0))', 'WD.n(e, "max_mps", float(_cfg("roll", "max_mps", 55.0)))', 1),
    ('float(_cfg("roll", "cart_bank_deg", 35.0))', 'WD.n(e, "cart_bank_deg", float(_cfg("roll", "cart_bank_deg", 35.0)))', 1),
    ('float(_cfg("roll", "tumble_dive_deg", 15.0))', 'WD.n(e, "tumble_dive_deg", float(_cfg("roll", "tumble_dive_deg", 15.0)))', 1),
    ('float(_cfg("roll", "spin_max_dps", 260.0))', 'WD.n(e, "spin_max_dps", float(_cfg("roll", "spin_max_dps", 260.0)))', 1),
    ('float(_cfg("roll", "spin_slide_dps", 80.0))', 'WD.n(e, "spin_slide_dps", float(_cfg("roll", "spin_slide_dps", 80.0)))', 2),
    # each ground slam: no hop for heavy hulls, more speed and spin lost, the slam kept for the dig-in
    ('\t\t\tif fall > float(_cfg("roll", "hop_min_mps", 3.0)):\n',
     '\t\t\tWD.slam(e, fall)' + TAG + ': the hardest slam sets the dig-in (off: nothing)\n'
     '\t\t\tif fall > WD.n(e, "hop_min_mps", float(_cfg("roll", "hop_min_mps", 3.0))):\n', 1),
    ('float(_cfg("roll", "hop_k", 0.35))', 'WD.n(e, "hop_k", float(_cfg("roll", "hop_k", 0.35)))', 1),
    ('float(_cfg("roll", "spin_keep", 0.7))', 'WD.n(e, "spin_keep", float(_cfg("roll", "spin_keep", 0.7)))', 1),
    ('float(_cfg("roll", "hop_keep", 0.7))', 'WD.n(e, "hop_keep", float(_cfg("roll", "hop_keep", 0.7)))', 2),
    # easing onto its resting side: it pivots on the ground (it used to lift its low corner and drop ~2 m, again and again: a staircase of slams)
    ('\t\t\t\tw.global_basis = (Basis(ax.normalized(), step) * b).orthonormalized()\n',
     '\t\t\t\tw.global_basis = (Basis(ax.normalized(), step) * b).orthonormalized()\n\t\t\t\tWD.hold_down(self, e, w)' + TAG + ': kept on the ground while it turns over (off: nothing)\n', 1),
    # friction and the time limit
    ('float(_cfg("roll", "decel_sand_mps2" if String(e.r_ground) == "sand" else "decel_hard_mps2", 8.0))',
     'WD.n(e, "decel_sand_mps2" if String(e.r_ground) == "sand" else "decel_hard_mps2", float(_cfg("roll", "decel_sand_mps2" if String(e.r_ground) == "sand" else "decel_hard_mps2", 8.0)))', 1),
    ('float(_cfg("roll", "decel_roll_mps2", 12.0))', 'WD.n(e, "decel_roll_mps2", float(_cfg("roll", "decel_roll_mps2", 12.0)))', 1),
    ('float(_cfg("roll", "max_s", 16.0))', 'WD.n(e, "max_s", float(_cfg("roll", "max_s", 16.0)))', 1),
    # at rest: sunk into the ground
    ('\t\t\tw.global_position.y -= g2\n', '\t\t\tw.global_position.y -= g2\n\t\t\tWD.settle(e, w)' + TAG + ': it digs in by its hardest slam (off: nothing)\n', 1),
    ('\t\t\t\t(w as Node3D).global_position.y -= maxf(0.0, gap)\n',
     '\t\t\t\t(w as Node3D).global_position.y -= maxf(0.0, gap)\n\t\t\t\tWD.settle(e, w, float(e.fall_v))' + TAG + ': a hull dropped from the air digs in too (off: nothing)\n', 1),
]


def main():
    if len(sys.argv) < 2:
        print(__doc__)
        return 2
    tree = os.path.abspath(sys.argv[1])
    mode = sys.argv[2] if len(sys.argv) > 2 else ""
    path = os.path.join(tree, REL)
    bak = path + ".wreckdig_v70.bak"
    if mode == "--revert":
        if not os.path.exists(bak):
            print("WRECKDIG revert: no backup")
            return 1
        shutil.copyfile(bak, path)
        os.remove(bak)
        for f in NEW_FILES:
            p = os.path.join(tree, f)
            if os.path.exists(p):
                os.remove(p)
        print("WRECKDIG reverted")
        return 0
    with open(path, "r", encoding="utf-8", newline="") as fh:
        text = fh.read()
    crlf = "\r\n" in text
    if crlf:
        text = text.replace("\r\n", "\n")
    if "fps/v70/wreckdig/wreckdig.gd" in text:
        print("WRECKDIG already applied")
        return 0 if mode == "--check" else 1
    bad = []
    out = text
    for old, new, n in SUBS:
        got = out.count(old)
        if got != n:
            bad.append("%r: found %d, want %d" % (old[:70], got, n))
            continue
        out = out.replace(old, new)
    if bad:
        print("WRECKDIG anchors FAIL:\n  " + "\n  ".join(bad))
        return 1
    if mode == "--check":
        print("WRECKDIG check OK (%d edits)" % len(SUBS))
        return 0
    shutil.copyfile(path, bak)
    if crlf:
        out = out.replace("\n", "\r\n")
    with open(path, "w", encoding="utf-8", newline="") as fh:
        fh.write(out)
    for f in NEW_FILES:
        src = os.path.join(FILES, f)
        dst = os.path.join(tree, f)
        os.makedirs(os.path.dirname(dst), exist_ok=True)
        shutil.copyfile(src, dst)
    print("WRECKDIG applied (%d edits + %d files)" % (len(SUBS), len(NEW_FILES)))
    return 0


if __name__ == "__main__":
    sys.exit(main())
