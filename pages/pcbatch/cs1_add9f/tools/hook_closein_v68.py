#!/usr/bin/env python3
"""CLOSEIN_V68 brain hook (CS1 ADD9f), stdlib only. Row CLOSEIN-PUTBACK.
  python hook_closein_v68.py <game root> --check | --apply | --remove
One marked line goes into fps/merge02/brain.gd _decide, right BEFORE the line that starts
    <TAB>if LadderV63.decide(self, now):
(it must occur exactly once). The file's own line ending (CRLF or LF) is kept. --apply saves the original bytes in
hook_closein_v68.orig/<key>/ next to this tool, with put_back.json (sha before/after). --remove refuses unless the file is at the applied sha,
then writes the original back byte-exact. No --force."""
import hashlib, json, os, sys
TOOL = os.path.dirname(os.path.abspath(__file__))
REL = "fps/merge02/brain.gd"
ANCHOR = b"\tif LadderV63.decide(self, now):"
HOOK = (b'\tif load("res://fps/v68/underfire/closein.gd").decide(self, now): return   '
        b'# CS1 ADD9f CLOSEIN_V68 (closein_v68): shot at by a turret past his gun\'s range: close in or take cover (off: false at once)')
MARK = b"CLOSEIN_V68"
def h(b): return hashlib.sha256(b).hexdigest()
def main():
    if len(sys.argv) != 3 or sys.argv[2] not in ("--check", "--apply", "--remove"):
        print(__doc__); return 1
    root, mode = os.path.abspath(sys.argv[1]), sys.argv[2]
    key = h(root.encode())[:16]
    sdir = os.path.join(TOOL, "hook_closein_v68.orig", key)
    pj = os.path.join(sdir, "put_back.json")
    p = os.path.join(root, REL)
    if not os.path.isfile(p):
        print("CLOSEIN-HOOK: FAIL (no %s)" % REL); return 2
    data = open(p, "rb").read()
    lines = data.split(b"\n")
    at = [i for i, l in enumerate(lines) if l.startswith(ANCHOR)]
    marked = [i for i, l in enumerate(lines) if MARK in l]
    print("  %s sha16 %s, anchor lines %s, hook lines %s" % (REL, h(data)[:16], [i + 1 for i in at], [i + 1 for i in marked]))
    if mode == "--check":
        return 0
    if mode == "--apply":
        if marked or len(at) != 1 or os.path.isfile(pj):
            print("CLOSEIN-HOOK APPLY: FAIL (refused, nothing changed: %s)" % ("already hooked" if marked else "saved state exists" if os.path.isfile(pj) else "anchor count %d" % len(at))); return 2
        eol = b"\r" if lines[at[0]].endswith(b"\r") else b""
        lines.insert(at[0], HOOK + eol)
        out = b"\n".join(lines)
        os.makedirs(sdir, exist_ok=True)
        open(os.path.join(sdir, "brain.gd"), "wb").write(data)
        json.dump({"root": root, "file": REL, "before": h(data), "after": h(out)}, open(pj, "w"), indent=1)
        open(p, "wb").write(out)
        print("CLOSEIN-HOOK APPLY: PASS (%s %s -> %s, line %d)" % (REL, h(data)[:16], h(out)[:16], at[0] + 1)); return 0
    if not os.path.isfile(pj):
        print("CLOSEIN-PUTBACK: FAIL (refused: no saved state for this root)"); return 2
    st = json.load(open(pj))
    if h(data) != st["after"]:
        print("CLOSEIN-PUTBACK: FAIL (refused, nothing changed: %s is %s, not the applied %s)" % (REL, h(data)[:16], st["after"][:16])); return 2
    orig = open(os.path.join(sdir, "brain.gd"), "rb").read()
    open(p, "wb").write(orig)
    os.remove(pj); os.remove(os.path.join(sdir, "brain.gd")); os.rmdir(sdir)
    ok = h(open(p, "rb").read()) == st["before"]
    print("CLOSEIN-PUTBACK: %s (%s back to %s)" % ("PASS" if ok else "FAIL", REL, st["before"][:16])); return 0 if ok else 3
if __name__ == "__main__":
    sys.exit(main())
