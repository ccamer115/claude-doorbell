#!/usr/bin/env python3
"""V69 ROLLTAKEOFF (rolltakeoff_v69) hook installer. Fiction: a video game.

Usage (from the package folder, pointing at a build's source folder):
  python -I tools/patch_rolltakeoff_v69.py <source_dir>            # check every anchor, then apply
  python -I tools/patch_rolltakeoff_v69.py <source_dir> --check    # check only, write nothing
  python -I tools/patch_rolltakeoff_v69.py <source_dir> --revert   # put back the .stallflight_v69.bak copy, remove the copied files

Copies files/ (the module, its data file, its gauge) into <source_dir> and adds 2 one-line hooks (the preload; the ground tick before the parked / Space block of tick_plane) in
fps/actors/dropship/controller.gd. Every hook is a pass-through while rolltakeoff_v69 is OFF. Apply stallflight_v69 first (its const line is this patch's anchor) (the data default).
Anchors were read from Experiments/x_v68fold2_2026-12-07/source (9 Dec 2026). Each edit lists its anchors in order of
preference; the first one found exactly once is used. If an edit has no such anchor, nothing is written.
Line endings are kept as they are (LF or CRLF).
"""
import json
import shutil
import sys
from pathlib import Path

MARK = "V69 ROLLTAKEOFF"
TAG = "rolltakeoff_v69"
HERE = Path(__file__).resolve().parent.parent
REL = "fps/actors/dropship/controller.gd"

# (name, [anchors], how, text). how: after_line = a new line after the anchor's line; before_line = a new line before the anchor; replace = the anchor becomes text.
EDITS = [
    ("const",
     ['const StallV69 := preload("res://fps/v69/stallflight/stallflight.gd")'],
     "after_line",
     'const RollV69 := preload("res://fps/v69/rolltakeoff/rolltakeoff.gd")   # V69 ROLLTAKEOFF (rolltakeoff_v69): wheeled fixed-wing craft roll on their wheels until the wings lift them; no Space hop (off: the hook does nothing)'),
    ("tick",
     ['\tif flight_state=="parked" and contact_count<4:\n\t\tflight_state = "flight"\n\tif space_edge:',
      '\tif flight_state=="parked" and contact_count<4:\r\n\t\tflight_state = "flight"\r\n\tif space_edge:'],
     "before_line",
     '\tif RollV69.tick(self,dt,cmd,space_edge): return   # V69 ROLLTAKEOFF (rolltakeoff_v69): a wheeled fixed-wing craft on the ground is the wheels\' tick: roll, steer, brake, lift off when the wings carry it (off: nothing)'),
]


# Costa 9 Dec 23:31Z (card "Stronger engines, about 450 m"): fighter engine push at a standstill = 1.6 g. The number lives in STALLFLIGHT's data file
# (values.craft.<id>.thrust_static_g); this patch sets it there and --revert puts the file back.
SF_DATA = "data/v69/stallflight.json"
ENGINES = {"sabre": 1.6, "longsword": 1.6}
ENGINE_DOC = "Costa 9 Dec 23:31Z: stronger fighter engines for a takeoff roll of about 450 m (rolltakeoff_v69)."


def set_engines(src: Path, write: bool):
    p = src / SF_DATA
    if not p.exists():
        return [f"missing {SF_DATA} (apply stallflight_v69 first)"]
    d = json.loads(p.read_text(encoding="utf-8"))
    craft = d.setdefault("values", {}).setdefault("craft", {})
    for cid, g in ENGINES.items():
        row = craft.setdefault(cid, {})
        row["thrust_static_g"] = g
        row["_doc"] = ENGINE_DOC
    if write:
        shutil.copy2(p, src / (SF_DATA + "." + TAG + ".bak"))
        p.write_text(json.dumps(d, indent=1, ensure_ascii=False) + "\n", encoding="utf-8")
        print("set fighter thrust_static_g 1.6 in", SF_DATA)
    return []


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
        elif how == "before_line":
            i = text.index(hit)
            eol = "\r\n" if "\r\n" in hit or text[text.find("\n", i) - 1] == "\r" else "\n"
            text = text[:i] + new + eol + text[i:]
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
        sbak = src / (SF_DATA + "." + TAG + ".bak")
        if sbak.exists():
            shutil.copy2(sbak, src / SF_DATA)
            sbak.unlink()
            print("reverted", SF_DATA)
        for f in (HERE / "files").rglob("*"):
            if f.is_file():
                t = src / f.relative_to(HERE / "files")
                if t.exists():
                    t.unlink()
                    print("removed", t.relative_to(src))
        return 0
    text, errs = plan(src)
    errs += set_engines(src, False)
    for e in errs:
        print("ANCHOR FAIL:", e)
    if errs:
        print("ROLLTAKEOFF PATCH: nothing written")
        return 1
    print("ROLLTAKEOFF PATCH: all %d edits have an anchor that matches once" % len(EDITS))
    if mode == "--check":
        return 0
    shutil.copy2(src / REL, bak)
    (src / REL).write_bytes(text.encode("utf-8"))
    print("hooked", REL)
    set_engines(src, True)
    for f in (HERE / "files").rglob("*"):
        if f.is_file():
            t = src / f.relative_to(HERE / "files")
            t.parent.mkdir(parents=True, exist_ok=True)
            shutil.copy2(f, t)
            print("copied", t.relative_to(src))
    return 0


if __name__ == "__main__":
    sys.exit(main())
