#!/usr/bin/env python3
"""V69 STRIKE (strike_v69) hook installer. Fiction: a video game.

Usage (from the package folder, pointing at a build's source folder):
  python -I tools/patch_strike_v69.py <source_dir>            # check every anchor, then apply
  python -I tools/patch_strike_v69.py <source_dir> --check    # check only, write nothing
  python -I tools/patch_strike_v69.py <source_dir> --revert   # put back the .strike_v69.bak copies, remove the copied files

Copies files/ (fps/v69/strike/, data/v69/strike.json, tests/v69strike/) into <source_dir> and adds four hooks:
  fps/systems/demo.gd   Strike.attach(self) after the arms install; cmd = Strike.gun_cmd(self, cmd) just before rifle.tick
  fps/v58/req/cfg.gd    catalogue(): out.append_array(Strike.rows())   (the Orbital Uplink row)
  fps/v58/req/req.gd    request(): the Uplink row goes to Strike.request_uplink (no pad), after the Marines row's line
Every hook is a pass-through while strike_v69 is OFF. Each edit must find its anchor exactly once or nothing is written. Line endings are kept.
"""
import shutil
import sys
from pathlib import Path

MARK = "V69 STRIKE"
TAG = "strike_v69"
HERE = Path(__file__).resolve().parent.parent
DEMO = "fps/systems/demo.gd"
CFG = "fps/v58/req/cfg.gd"
REQ = "fps/v58/req/req.gd"
S = 'load("res://fps/v69/strike/strike.gd")'

EDITS = {
    DEMO: [
        ("attach",
         ['\t\tarms_v58.setup(self)\n', '\t\tarms_v58.setup(self)\r\n'],
         "after_line",
         '\t' + S + '.attach(self)   # V69 STRIKE (strike_v69): the designator on key 3, the strike manager, the Uplink; nothing with the switch off'),
        ("gun_cmd",
         ['\tif rifle != null:\n\t\trifle.tick(dt,cmd if possession.mode=="ON_FOOT"', '\tif rifle != null:\r\n\t\trifle.tick(dt,cmd if possession.mode=="ON_FOOT"'],
         "before_line",
         '\tcmd = ' + S + '.gun_cmd(self, cmd)   # V69 STRIKE (strike_v69): while the designator is raised it reads fire/aim and the gun gets neither (off: cmd as it came)'),
    ],
    CFG: [
        ("rows",
         ['\tout.append_array(load("res://fps/v67/survpad/survpad.gd").rows())'],
         "after_line",
         '\tout.append_array(' + S + '.rows())   # V69 STRIKE (strike_v69): the Orbital Uplink row; off: []'),
    ],
    REQ: [
        ("uplink",
         ['\t\treturn FB.request_marines(self, seat, row)'],
         "after_line",
         '\tif ' + S + '.is_uplink(row):   # V69 STRIKE (strike_v69): the Orbital Uplink needs no pad (a fixed spot); off: never true\n\t\treturn ' + S + '.request_uplink(self, seat, row)'),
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
        j = text.find("\n", i)
        eol = "\r\n" if j > 0 and text[j - 1:j] == "\r" else "\n"
        new_eol = new.replace("\n", eol) if eol == "\r\n" else new
        if how == "before_line":
            i = text.rfind("\n", 0, i) + 1
            text = text[:i] + new_eol + eol + text[i:]
        else:
            if j < 0:
                j = len(text)
            k = j - 1 if eol == "\r\n" else j
            text = text[:k] + eol + new_eol + text[k:]
    return text, errs


def main():
    if len(sys.argv) < 2:
        print(__doc__)
        return 2
    src = Path(sys.argv[1]).resolve()
    mode = sys.argv[2] if len(sys.argv) > 2 else ""
    rels = list(EDITS)
    if mode == "--revert":
        for rel in rels:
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
    texts = {}
    for rel in rels:
        text, e = plan_file(src, rel)
        errs += e
        texts[rel] = text
    for e in errs:
        print("ANCHOR FAIL:", e)
    if errs:
        print("STRIKE PATCH: nothing written")
        return 1
    print("STRIKE PATCH: all %d edits have an anchor that matches once" % sum(len(EDITS[r]) for r in texts))
    if mode == "--check":
        return 0
    for rel, text in texts.items():
        shutil.copy2(src / rel, src / (rel + "." + TAG + ".bak"))
        (src / rel).write_bytes(text.encode("utf-8"))
        print("hooked", rel)
    for f in (HERE / "files").rglob("*"):
        if f.is_file():
            t = src / f.relative_to(HERE / "files")
            t.parent.mkdir(parents=True, exist_ok=True)
            shutil.copy2(f, t)
            print("copied", t.relative_to(src))
    return 0


if __name__ == "__main__":
    sys.exit(main())
