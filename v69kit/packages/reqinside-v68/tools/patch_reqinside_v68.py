#!/usr/bin/env python3
"""V68 REQINSIDE (reqinside_v68) hook installer. Fiction: a video game.

Usage (from the package folder, pointing at a build's source folder):
  python -I tools/patch_reqinside_v68.py <source_dir>            # check every anchor, then apply (idempotent: refuses a second time)
  python -I tools/patch_reqinside_v68.py <source_dir> --check    # check only, write nothing
  python -I tools/patch_reqinside_v68.py <source_dir> --revert   # put back the .reqinside_v68.bak copies, remove the new files

Copies files/ (module, data, gauge) into <source_dir> and adds 4 hooks in 2 files:
  fps/v67/s4g/s4g.gd (1: the console rows), fps/v58/req/req.gd (3: floor, label, light + sign).
Every hook is a no-op while reqinside_v68 is OFF (the data default).
Anchors read from Experiments/x_v68fold2_2026-12-07/source (V68 fold2). Each must match exactly once or nothing is written.
"""
import shutil
import sys
from pathlib import Path

MARK = "V68 REQINSIDE"
HERE = Path(__file__).resolve().parent.parent
RI = 'load("res://fps/v68/reqinside/reqinside.gd")'

EDITS = {
    "fps/v67/s4g/s4g.gd": [
        ('\to["consoles"] = [] if control() == "noconsole" else (value("consoles", []) as Array).duplicate(true)   # RED CONTROL noconsole\n',
         None,
         f'\to["consoles"] = {RI}.consoles(o["consoles"])   # V68 REQINSIDE (reqinside_v68): the terminals inside the Depot and the Air Pad; off: unchanged\n',
         "after"),
    ],
    "fps/v58/req/req.gd": [
        ('\t\tpos.y = load("res://fps/v67/s4g/s4g.gd").console_y(pos)   # V67S4g (s4gpads_v67): on the desert floor; off: 0.0\n',
         None,
         f'\t\tvar ri68 = {RI}.floor_y(game, c)   # V68 REQINSIDE (reqinside_v68): an inside terminal stands on the building floor; off: null\n'
         '\t\tif ri68 != null:\n\t\t\tpos.y = float(ri68)\n',
         "after"),
        ('\t\tlabel.text = "REQUISITION\\nE · open   %s · from anywhere in the hangar" % Cfg.key_label() if Cfg.key_on() else "REQUISITION\\nE · open"\n',
         None,
         f'\t\tvar rl68 = {RI}.label_text(Cfg.key_on(), Cfg.key_label())   # V68 REQINSIDE (reqinside_v68): says where the vehicle comes out; off: null\n'
         '\t\tif rl68 != null:\n\t\t\tlabel.text = String(rl68)\n',
         "after"),
        ('\t\tholder.add_child(label)\n',
         None,
         f'\t\t{RI}.dress(holder, c)   # V68 REQINSIDE (reqinside_v68): a light over the terminal and a sign over the door; off: nothing\n',
         "after"),
    ],
}
NEW = ["data/v68/reqinside.json", "fps/v68/reqinside/reqinside.gd", "tests/v68reqinside/probe_reqinside.gd"]


def plan(src: Path):
    out, errs = {}, []
    for rel, edits in EDITS.items():
        p = src / rel
        if not p.exists():
            errs.append(f"missing {rel}")
            continue
        text = p.read_text(encoding="utf-8")
        if MARK in text:
            errs.append(f"{rel}: already has {MARK} hooks (applied before?)")
            continue
        for anchor, repl, ins, how in edits:
            n = text.count(anchor)
            if n != 1:
                errs.append(f"{rel}: anchor found {n} times (want 1): {anchor[:70]!r}")
                continue
            text = text.replace(anchor, repl if how == "replace" else (ins + anchor if how == "before" else anchor + ins))
        out[rel] = text
    for rel in NEW:
        if not (HERE / "files" / rel).exists():
            errs.append(f"package file missing: files/{rel}")
    return out, errs


def main():
    if len(sys.argv) < 2:
        print(__doc__)
        return 2
    src = Path(sys.argv[1]).resolve()
    if not (src / "project.godot").exists():
        print(f"FAIL: {src} has no project.godot")
        return 2
    if "--revert" in sys.argv:
        for rel in EDITS:
            b = src / (rel + ".reqinside_v68.bak")
            if b.exists():
                shutil.copy2(b, src / rel)
                b.unlink()
                print("reverted", rel)
        for rel in NEW:
            if (src / rel).exists():
                (src / rel).unlink()
                print("removed", rel)
        return 0
    out, errs = plan(src)
    if errs:
        print("FAIL:\n  " + "\n  ".join(errs))
        return 1
    print(f"CHECK OK: {sum(len(v) for v in EDITS.values())} hooks in {len(EDITS)} files, {len(NEW)} new files")
    if "--check" in sys.argv:
        return 0
    for rel, text in out.items():
        shutil.copy2(src / rel, src / (rel + ".reqinside_v68.bak"))
        crlf = b"\r\n" in (src / rel).read_bytes()   # req.gd is CRLF on the PC tree: keep each file's own line ends
        (src / rel).write_text(text, encoding="utf-8", newline="\r\n" if crlf else "\n")
        print("hooked", rel)
    for rel in NEW:
        (src / rel).parent.mkdir(parents=True, exist_ok=True)
        shutil.copy2(HERE / "files" / rel, src / rel)
        print("copied", rel)
    print("APPLIED. Switch: data/v68/reqinside.json flags.reqinside_v68 (OFF); env REACH_REQINSIDE_V68=on to try.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
