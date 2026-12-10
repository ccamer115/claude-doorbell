#!/usr/bin/env python3
"""HOVERTRIM (hovertrim_v68, MOTH_V68e). Fiction: a video game.
  python -I tools/patch_hovertrim_v68.py <source_dir> --check    # anchors only, writes nothing
  python -I tools/patch_hovertrim_v68.py <source_dir>            # copy files/, add the 2 lines to fps/v66/enginedmg/engines.gd
  python -I tools/patch_hovertrim_v68.py <source_dir> --revert   # take the 2 lines out again
Both lines are a pass-through while hovertrim_v68 is OFF."""
import shutil, sys
from pathlib import Path
HERE = Path(__file__).resolve().parent.parent
TARGET = "fps/v66/enginedmg/engines.gd"
EDITS = [
    ('const F := preload("res://fps/v67/flightdmg/flightdmg.gd")',
     'const HoverTrimV68 := preload("res://fps/v68/hovertrim/hovertrim.gd")   # V68 HOVERTRIM (hovertrim_v68): a healthy craft is in trim, whatever its engine layout\n', "before"),
    ('\t\tvar ta := F.torque(c, s, tw)\n',
     '\t\tta = HoverTrimV68.residual(c, s, tw, ta)   # V68 HOVERTRIM (hovertrim_v68): minus the torque of the same craft with every engine whole (OFF: unchanged)\n', "after"),
]
def main():
    if len(sys.argv) < 2: print(__doc__); return 2
    src = Path(sys.argv[1]); mode = sys.argv[2] if len(sys.argv) > 2 else ""
    p = src / TARGET
    if not p.is_file(): print("HOVERTRIM PATCH: missing", TARGET); return 1
    raw = p.read_bytes(); crlf = b"\r\n" in raw
    s = raw.decode("utf-8").replace("\r\n", "\n")
    if mode == "--revert":
        for _, add, _w in EDITS: s = s.replace(add, "")
        p.write_bytes((s.replace("\n", "\r\n") if crlf else s).encode("utf-8")); print("HOVERTRIM PATCH: reverted"); return 0
    if all(add in s for _, add, _w in EDITS): print("HOVERTRIM PATCH: already applied"); return 0
    bad = []
    for anchor, add, where in EDITS:
        lines = [i for i, ln in enumerate(s.split("\n")) if ln.startswith(anchor.rstrip("\n"))] if where == "before" else None
        n = len(lines) if lines is not None else s.count(anchor)
        if n != 1: bad.append("%r matches %d times" % (anchor[:50], n))
    if bad: print("HOVERTRIM PATCH: FAIL", "; ".join(bad)); return 1
    if mode == "--check": print("HOVERTRIM PATCH: both edits have an anchor that matches once"); return 0
    for anchor, add, where in EDITS:
        if where == "after": s = s.replace(anchor, anchor + add, 1)
        else:
            ls = s.split("\n"); i = [k for k, ln in enumerate(ls) if ln.startswith(anchor)][0]
            ls.insert(i, add.rstrip("\n")); s = "\n".join(ls)
    p.write_bytes((s.replace("\n", "\r\n") if crlf else s).encode("utf-8"))
    for f in (HERE / "files").rglob("*"):
        if f.is_file():
            d = src / f.relative_to(HERE / "files"); d.parent.mkdir(parents=True, exist_ok=True); shutil.copy2(f, d); print("copied", f.relative_to(HERE / "files"))
    print("HOVERTRIM PATCH: applied"); return 0
sys.exit(main())
