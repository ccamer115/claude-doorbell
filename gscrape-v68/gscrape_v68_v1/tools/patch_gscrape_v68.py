#!/usr/bin/env python3
"""V68 GSCRAPE (gscrape_v68) hook installer. Fiction: a video game.

Usage (from the package folder, pointing at a build's source folder):
  python -I tools/patch_gscrape_v68.py <source_dir>            # check every anchor, then apply
  python -I tools/patch_gscrape_v68.py <source_dir> --check    # check only, write nothing
  python -I tools/patch_gscrape_v68.py <source_dir> --revert   # put back the .gscrape_v68.bak copy, remove the copied files

Copies files/ (the module, its data file, its gauge) into <source_dir> and adds 3 one-line hooks in
fps/actors/dropship/controller.gd. Every hook is a pass-through while gscrape_v68 is OFF (the data default).
Anchors were read from Experiments/x_v68fold2_2026-12-07/source (9 Dec 2026). Each edit lists its anchors in order of
preference; the first one found exactly once is used. If an edit has no such anchor, nothing is written.
Line endings are kept as they are (LF or CRLF).
"""
import shutil
import sys
from pathlib import Path

MARK = "V68 GSCRAPE"
TAG = "gscrape_v68"
HERE = Path(__file__).resolve().parent.parent
REL = "fps/actors/dropship/controller.gd"

# (name, [anchors], how, text). how: after_line = a new line after the anchor's line; replace = the anchor becomes text.
EDITS = [
    ("const",
     ['const CrashDSV66 := preload("res://fps/v66/crash/deadstick.gd")'],
     "after_line",
     'const GScrapeV68 := preload("res://fps/v68/gscrape/gscrape.gd")   # V68 GSCRAPE (gscrape_v68): the four ground-scrape bands (off: both hooks return their input)'),
    ("travel",
     ['\t\tif flight_state=="flight": load("res://fps/v66/bfflight/jetstall.gd").tick(self,dt)',
      '\t\tif ff_on:FlyFeelV65.travel(self,dt)'],
     "after_line",
     '\t\tif flight_state=="flight": velocity = GScrapeV68.travel(self,dt,velocity)   # V68 GSCRAPE (gscrape_v68): during a hop or a strike the craft flies on its own momentum, the tumble turns it (off: velocity as it was)'),
    ("contact",
     ['\t\tv58_crash_tick(dt,closing_v58,cp66_count(),wanted_speed)'],
     "replace",
     '\t\tv58_crash_tick(dt,GScrapeV68.contact(self,dt,old_velocity,closing_v58),cp66_count(),wanted_speed)   # V68 GSCRAPE (gscrape_v68): a ground touch in fast flight is sorted into kiss / scrape / strike / hard (0.0 = handled; off: closing_v58 as it was)   #'),
]


def plan(src: Path):
    p = src / REL
    if not p.exists():
        return None, [f"missing {REL}"]
    text = p.read_bytes().decode("utf-8")
    if MARK in text:
        return None, [f"{REL}: already has {MARK} hooks (applied before?)"]
    errs = []
    for name, anchors, how, new in EDITS:
        hit = None
        counts = []
        for a in anchors:
            n = text.count(a)
            counts.append(n)
            if n == 1:
                hit = a
                break
        if hit is None:
            errs.append(f"{REL}: edit '{name}': no anchor found exactly once (counts {counts}): {anchors[0][:70]!r}")
            continue
        if how == "replace":
            text = text.replace(hit, new)
        else:
            i = text.index(hit)
            j = text.find("\n", i)
            if j < 0:
                j = len(text)
            eol = "\r\n" if text[j - 1:j] == "\r" else "\n"
            k = j - 1 if eol == "\r\n" else j
            text = text[:k] + eol + new + text[k:]
    return text, errs


def main():
    if len(sys.argv) < 2:
        print(__doc__)
        return 2
    src = Path(sys.argv[1]).resolve()
    mode = sys.argv[2] if len(sys.argv) > 2 else ""
    bak = src / (REL + "." + TAG + ".bak")
    if mode == "--revert":
        if bak.exists():
            shutil.copy2(bak, src / REL)
            bak.unlink()
            print("reverted", REL)
        for f in (HERE / "files").rglob("*"):
            if f.is_file():
                t = src / f.relative_to(HERE / "files")
                if t.exists():
                    t.unlink()
                    print("removed", t.relative_to(src))
        return 0
    text, errs = plan(src)
    for e in errs:
        print("ANCHOR FAIL:", e)
    if errs:
        print("GSCRAPE PATCH: nothing written")
        return 1
    print("GSCRAPE PATCH: all %d edits have an anchor that matches once" % len(EDITS))
    if mode == "--check":
        return 0
    shutil.copy2(src / REL, bak)
    (src / REL).write_bytes(text.encode("utf-8"))
    print("hooked", REL)
    for f in (HERE / "files").rglob("*"):
        if f.is_file():
            t = src / f.relative_to(HERE / "files")
            t.parent.mkdir(parents=True, exist_ok=True)
            shutil.copy2(f, t)
            print("copied", t.relative_to(src))
    return 0


if __name__ == "__main__":
    sys.exit(main())
