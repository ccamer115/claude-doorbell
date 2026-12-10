#!/usr/bin/env python3
"""CLOSEIN_V68 brain hook (CS1 ADD9f..9j), stdlib only. Row CLOSEIN-PUTBACK.
  python hook_closein_v68.py <game root> --check | --apply | --remove
One marked line goes into fps/merge02/brain.gd _decide, right BEFORE the line that starts
    <TAB>if LadderV63.decide(self, now):
(exactly once). The file's own line ending (CRLF or LF) is kept.
ADD9j (PC 01:20Z: "put-back pointed at a missing backup"): the 9f-9i tool kept its backup INSIDE the unzipped package (tools/hook_closein_v68.orig/
<key of the root path>/), so a fresh unzip, or the same tree named by another path spelling, lost it. Now:
  --remove needs NO backup: the hook line is a pure insertion, so deleting exactly that line (it must occur once, byte-exact) gives the original
  bytes back. If a backup exists (the old place, or <root>_closein_putback/ beside the tree), its sha is checked against the result.
  --apply writes its backup to <root>_closein_putback/ beside the game tree (outside it, so the tree compares byte-identical), not in the package.
This tool also removes a hook applied by the 9f-9i tool (same line). No --force."""
import hashlib, json, os, sys
TOOL = os.path.dirname(os.path.abspath(__file__))
REL = "fps/merge02/brain.gd"
ANCHOR = b"\tif LadderV63.decide(self, now):"
HOOK = (b'\tif load("res://fps/v68/underfire/closein.gd").decide(self, now): return   '
        b'# CS1 ADD9f CLOSEIN_V68 (closein_v68): shot at by a turret past his gun\'s range: close in or take cover (off: false at once)')
MARK = b"CLOSEIN_V68"
def h(b): return hashlib.sha256(b).hexdigest()
def norm(p): return os.path.normcase(os.path.realpath(os.path.abspath(p))).rstrip("\\/")
def main():
    if len(sys.argv) != 3 or sys.argv[2] not in ("--check", "--apply", "--remove"):
        print(__doc__); return 1
    root, mode = norm(sys.argv[1]), sys.argv[2]
    side = root + "_closein_putback"
    pj = os.path.join(side, "put_back.json")
    old = [os.path.join(TOOL, "hook_closein_v68.orig", h(os.path.abspath(sys.argv[1]).encode())[:16], "put_back.json"),
           os.path.join(TOOL, "hook_closein_v68.orig", h(root.encode())[:16], "put_back.json")]
    p = os.path.join(root, REL)
    if not os.path.isfile(p):
        print("CLOSEIN-HOOK: FAIL (no %s under %s)" % (REL, root)); return 2
    data = open(p, "rb").read()
    lines = data.split(b"\n")
    at = [i for i, l in enumerate(lines) if l.startswith(ANCHOR)]
    marked = [i for i, l in enumerate(lines) if MARK in l]
    print("  %s sha16 %s, anchor lines %s, hook lines %s; backup %s" % (REL, h(data)[:16], [i + 1 for i in at], [i + 1 for i in marked],
          pj if os.path.isfile(pj) else next((o for o in old if os.path.isfile(o)), "none (not needed for --remove)")))
    if mode == "--check":
        return 0
    if mode == "--apply":
        if marked or len(at) != 1:
            print("CLOSEIN-HOOK APPLY: FAIL (refused, nothing changed: %s)" % ("already hooked" if marked else "anchor count %d" % len(at))); return 2
        eol = b"\r" if lines[at[0]].endswith(b"\r") else b""
        lines.insert(at[0], HOOK + eol)
        out = b"\n".join(lines)
        os.makedirs(side, exist_ok=True)
        open(os.path.join(side, "brain.gd"), "wb").write(data)
        json.dump({"root": root, "file": REL, "before": h(data), "after": h(out)}, open(pj, "w"), indent=1)
        open(p, "wb").write(out)
        print("CLOSEIN-HOOK APPLY: PASS (%s %s -> %s, line %d; backup %s)" % (REL, h(data)[:16], h(out)[:16], at[0] + 1, side)); return 0
    # --remove: delete exactly the hook line
    hk = [i for i, l in enumerate(lines) if l.rstrip(b"\r") == HOOK]
    if len(hk) != 1 or len(marked) != 1:
        print("CLOSEIN-PUTBACK: FAIL (refused, nothing changed: exact hook line found %d times, marked lines %d)" % (len(hk), len(marked))); return 2
    del lines[hk[0]]
    out = b"\n".join(lines)
    want = None
    for f in [pj] + old:
        if os.path.isfile(f):
            want = json.load(open(f))["before"]; break
    if want is not None and h(out) != want:
        print("CLOSEIN-PUTBACK: FAIL (refused, nothing changed: without the hook line the file is %s, its backup says %s: brain.gd changed since)" % (h(out)[:16], want[:16])); return 2
    open(p, "wb").write(out)
    if os.path.isfile(pj):
        os.remove(pj)
        if os.path.isfile(os.path.join(side, "brain.gd")): os.remove(os.path.join(side, "brain.gd"))
        if os.path.isdir(side) and not os.listdir(side): os.rmdir(side)
    print("CLOSEIN-PUTBACK: PASS (%s -> %s, %s)" % (REL, h(out)[:16], "matches its backup" if want else "no backup: the hook line removed byte-exact")); return 0
if __name__ == "__main__":
    sys.exit(main())
