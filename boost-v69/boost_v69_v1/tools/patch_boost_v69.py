#!/usr/bin/env python3
"""V69 BOOST (boost_v69) hook installer. Fiction: a video game.

Usage (from the package folder, pointing at a build's source folder):
  python -I tools/patch_boost_v69.py <source_dir>            # check every anchor, then apply
  python -I tools/patch_boost_v69.py <source_dir> --check    # check only, write nothing
  python -I tools/patch_boost_v69.py <source_dir> --revert   # put back the .boost_v69.bak copies, remove the copied files

Apply AFTER stallflight_v69 (v1.4f or later: it reads the craft meta "sf69_extra_g") and AFTER rolltakeoff_v69; rerun after either is re-applied.
Copies files/ (the module, its data file, its gauge) into <source_dir> and adds:
  fps/actors/dropship/controller.gd   the preload; BoostV69.flight just before the StallV69.travel line of tick_plane
  fps/v69/rolltakeoff/rolltakeoff.gd  the preload; BoostV69.roll after _air in _roll; BoostV69.roll_done after _roll's boost_active line
  data/v69/stallflight.json           values.craft.<id>.boost_g for craft whose row has sf_boost_g (the Trebuchet's weaker kick)
rolltakeoff.gd missing = the fighters' runway boost is skipped with a note (the in-flight boost still installs).
Every hook is a pass-through while boost_v69 is OFF. Each edit must find its anchor exactly once or nothing is written. Line endings are kept.
"""
import json
import shutil
import sys
from pathlib import Path

MARK = "V69 BOOST"
TAG = "boost_v69"
HERE = Path(__file__).resolve().parent.parent
CTRL = "fps/actors/dropship/controller.gd"
ROLL = "fps/v69/rolltakeoff/rolltakeoff.gd"
SF_GD = "fps/v69/stallflight/stallflight.gd"
SF_DATA = "data/v69/stallflight.json"

# (name, [anchors], how, text). how: after_line = a new line after the anchor's line; before_line = a new line before the anchor's line.
EDITS = {
    CTRL: [
        ("const",
         ['const StallV69 := preload("res://fps/v69/stallflight/stallflight.gd")'],
         "after_line",
         'const BoostV69 := preload("res://fps/v69/boost/boost.gd")   # V69 BOOST (boost_v69): the Shift boost is real extra push in FLIGHT mode, a kind and length per craft (off: the hook does nothing)'),
        ("flight",
         ['\t\tStallV69.travel(self,dt,cmd)'],
         "before_line",
         '\t\tBoostV69.flight(self,dt,cmd)   # V69 BOOST (boost_v69): while the boost burns, ask STALLFLIGHT for this craft\'s extra push along the nose (off: nothing)'),
    ],
    ROLL: [
        ("const",
         ['const FF := preload("res://fps/v68/freefall/freefall.gd")'],
         "after_line",
         'const BoostV69 := preload("res://fps/v69/boost/boost.gd")   # V69 BOOST (boost_v69): the fighters\' boost also burns on the takeoff roll'),
        ("roll",
         ['\tvar keep := _air(c, s, spd, braking)\n\tvar vs: float = s.vs', '\tvar keep := _air(c, s, spd, braking)\r\n\tvar vs: float = s.vs'],
         "after_line",
         '\tBoostV69.roll(c, dt, cmd, spd, braking, float(s.thr))   # V69 BOOST (boost_v69): Shift on the roll adds this craft\'s push to the thrust the step is about to use (off: nothing)'),
        ("roll_done",
         ['\tc.boost_active = false\n\tc.load_value = clampf(0.3 + float(s.thr) * 0.4, 0.1, 1.0)', '\tc.boost_active = false\r\n\tc.load_value = clampf(0.3 + float(s.thr) * 0.4, 0.1, 1.0)'],
         "after_line",
         '\tBoostV69.roll_done(c)   # V69 BOOST (boost_v69): the boost bar shows the burn on the roll (off: nothing)'),
    ],
}


def plan_file(src: Path, rel: str):
    p = src / rel
    if not p.exists():
        return None, [f"missing {rel}"]
    text = p.read_bytes().decode("utf-8")
    if MARK in text:
        return None, [f"{rel}: already has {MARK} hooks (applied before?)"]
    errs = []
    for name, anchors, how, new in EDITS[rel]:
        hit = None
        counts = []
        for a in anchors:
            n = text.count(a)
            counts.append(n)
            if n == 1:
                hit = a
                break
        if hit is None:
            errs.append(f"{rel}: edit '{name}': no anchor found exactly once (counts {counts}): {anchors[0][:70]!r}")
            continue
        i = text.index(hit)
        if how == "before_line":
            i = text.rfind("\n", 0, i) + 1
            j = text.find("\n", i)
            eol = "\r\n" if text[j - 1:j] == "\r" else "\n"
            text = text[:i] + new + eol + text[i:]
        else:
            j = text.find("\n", i)
            if j < 0:
                j = len(text)
            eol = "\r\n" if text[j - 1:j] == "\r" else "\n"
            k = j - 1 if eol == "\r\n" else j
            text = text[:k] + eol + new + text[k:]
    return text, errs


def kick_rows():
    d = json.loads((HERE / "files/data/v69/boost.json").read_text(encoding="utf-8"))
    return {cid: float(r["sf_boost_g"]) for cid, r in d["values"]["craft"].items() if "sf_boost_g" in r}


def set_kicks(src: Path, write: bool):
    p = src / SF_DATA
    if not p.exists():
        return [f"missing {SF_DATA} (apply stallflight_v69 first)"]
    d = json.loads(p.read_text(encoding="utf-8"))
    craft = d.setdefault("values", {}).setdefault("craft", {})
    for cid, g in kick_rows().items():
        row = craft.setdefault(cid, {})
        row["boost_g"] = g
        row["_doc_boost"] = "boost_v69 (Costa 10 Dec 11:11Z table): this craft's Shift kick to 80 % of stall speed is a slower, heavier push."
    if write:
        shutil.copy2(p, src / (SF_DATA + "." + TAG + ".bak"))
        p.write_text(json.dumps(d, indent=1, ensure_ascii=False) + "\n", encoding="utf-8")
        print("set kick strengths", kick_rows(), "in", SF_DATA)
    return []


def main():
    if len(sys.argv) < 2:
        print(__doc__)
        return 2
    src = Path(sys.argv[1]).resolve()
    mode = sys.argv[2] if len(sys.argv) > 2 else ""
    rels = [CTRL, ROLL]
    if mode == "--revert":
        for rel in rels + [SF_DATA]:
            bak = src / (rel + "." + TAG + ".bak")
            if bak.exists():
                shutil.copy2(bak, src / rel)
                bak.unlink()
                print("reverted", rel)
        for f in (HERE / "files").rglob("*"):
            if f.is_file():
                t = src / f.relative_to(HERE / "files")
                if t.exists():
                    t.unlink()
                    print("removed", t.relative_to(src))
        return 0
    errs = []
    notes = []
    texts = {}
    sf = src / SF_GD
    if not sf.exists():
        errs.append(f"missing {SF_GD} (apply stallflight_v69 first)")
    elif "sf69_extra_g" not in sf.read_text(encoding="utf-8"):
        errs.append(f"{SF_GD} does not read the craft meta 'sf69_extra_g' (needs stallflight_v69 v1.4f or later)")
    for rel in rels:
        if rel == ROLL and not (src / rel).exists():
            notes.append("rolltakeoff_v69 is not in this tree: the runway boost is skipped (apply rolltakeoff, then rerun this patcher after --revert)")
            continue
        text, e = plan_file(src, rel)
        errs += e
        texts[rel] = text
    errs += set_kicks(src, False)
    for e in errs:
        print("ANCHOR FAIL:", e)
    if errs:
        print("BOOST PATCH: nothing written")
        return 1
    for n in notes:
        print("NOTE:", n)
    print("BOOST PATCH: all %d edits have an anchor that matches once" % sum(len(EDITS[r]) for r in texts))
    if mode == "--check":
        return 0
    for rel, text in texts.items():
        shutil.copy2(src / rel, src / (rel + "." + TAG + ".bak"))
        (src / rel).write_bytes(text.encode("utf-8"))
        print("hooked", rel)
    set_kicks(src, True)
    for f in (HERE / "files").rglob("*"):
        if f.is_file():
            t = src / f.relative_to(HERE / "files")
            t.parent.mkdir(parents=True, exist_ok=True)
            shutil.copy2(f, t)
            print("copied", t.relative_to(src))
    return 0


if __name__ == "__main__":
    sys.exit(main())
