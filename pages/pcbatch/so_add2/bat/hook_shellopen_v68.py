"""SHELLOPEN_V68 hook lines, v2 for ADD2 (Claude2, 9 Dec 2026). Fiction: a video game. Touches one file: fps/v66/craftw1/aboard.gd, two lines.
usage: python -I hook_shellopen_v68.py <TREE> --check | --apply | --remove
Line 1 (SHELLOPEN_V68): right under the line `ramp_open = want` (exactly once, under `if want != ramp_open:`) in aboard.gd's ramp toggle:
          load("res://fps/v68/shellopen/shellopen.gd").ramp(craft, want, anim)   # SHELLOPEN_V68 ...
Line 2 (ADD2): right under the line `load("res://fps/v66/vulghost/vulengines.gd").ensure(c)   # ...` (exactly once) in aboard.gd setup():
          load("res://fps/v68/shellopen/shellopen.gd").ensure(c)   # SHELLOPEN_V68 ADD2 ...
--apply   adds whichever line is missing (a tree with SHELLOPEN_V68's line 1 gets line 2). Safe to run twice. Keeps the file's line endings and every
          other byte. Writes hook_shellopen_v68.put_back.json next to this tool (sha before/after; 'master' = the sha with neither line,
          or SHELLOPEN_V68's own put-back 'before' from ..\\..\\bat\\ when this tool only saw the file with line 1).
--remove  the put-back: takes BOTH lines out (the file's sha256 is then compared with 'master', when known: the file before any shellopen hook).
--check   both present / partial / absent / BAD; exit 0 both present, 1 partial or absent, 2 BAD. BAD = no change is made by --apply/--remove."""
import sys, os, json, hashlib
REL = "fps/v66/craftw1/aboard.gd"
ANCHOR = b"ramp_open = want"
ABOVE = b"if want != ramp_open:"
CALL = b'load("res://fps/v68/shellopen/shellopen.gd").ramp(craft, want, anim)'
HOOK = CALL + b"   # SHELLOPEN_V68 (shellopen_v68): ramp down = the shell cut to the drawn opening; ramp up = the shell as before (both at the ramp clip's midpoint)"
ANCHOR2 = b'load("res://fps/v66/vulghost/vulengines.gd").ensure(c)'
CALL2 = b'load("res://fps/v68/shellopen/shellopen.gd").ensure(c)'
HOOK2 = CALL2 + b"   # SHELLOPEN_V68 ADD2 (shellopen_v68): the shell's pieces from set-up (the side pods cut in both ramp states, the ramp-up set; nothing with the switch off)"
def sha(b): return hashlib.sha256(b).hexdigest()
def scan(tree):
    path = os.path.join(tree, *REL.split("/"))
    if not os.path.isfile(path):
        return {"state": "BAD", "why": "file missing"}
    raw = open(path, "rb").read()
    nl = b"\r\n" if b"\r\n" in raw else b"\n"
    lines = raw.split(nl)
    anc = [i for i, l in enumerate(lines) if l.strip() == ANCHOR]
    anc2 = [i for i, l in enumerate(lines) if l.strip().startswith(ANCHOR2)]
    calls = [i for i, l in enumerate(lines) if CALL in l]
    calls2 = [i for i, l in enumerate(lines) if CALL2 in l]
    if len(anc) != 1:
        return {"state": "BAD", "why": "'ramp_open = want' found %d times" % len(anc)}
    if len(anc2) != 1:
        return {"state": "BAD", "why": "the vulengines ensure(c) line found %d times" % len(anc2)}
    a, a2 = anc[0], anc2[0]
    if a == 0 or lines[a - 1].strip() != ABOVE:
        return {"state": "BAD", "why": "the line above 'ramp_open = want' (line %d) is not 'if want != ramp_open:'" % (a + 1)}
    s = {"path": path, "raw": raw, "nl": nl, "lines": lines, "a": a, "a2": a2,
         "ind": lines[a][:len(lines[a]) - len(lines[a].lstrip())], "ind2": lines[a2][:len(lines[a2]) - len(lines[a2].lstrip())]}
    if calls and not (calls == [a + 1] and lines[a + 1].strip() == HOOK):
        return {"state": "BAD", "why": "a shellopen ramp call at line(s) %s, not (only) right under 'ramp_open = want'" % [c + 1 for c in calls]}
    if calls2 and not (calls2 == [a2 + 1] and lines[a2 + 1].strip() == HOOK2):
        return {"state": "BAD", "why": "a shellopen ensure call at line(s) %s, not (only) right under the vulengines ensure line" % [c + 1 for c in calls2]}
    s["has1"] = bool(calls); s["has2"] = bool(calls2)
    s["state"] = "present" if (calls and calls2) else ("partial (ramp line %s, setup line %s)" % ("present" if calls else "absent", "present" if calls2 else "absent") if (calls or calls2) else "absent")
    return s
def where(s):
    return " (ramp line %s, setup line %s)" % (str(s["a"] + 2) if s.get("has1") else "-", str(s["a2"] + 2) if s.get("has2") else "-")
def main():
    if len(sys.argv) != 3 or sys.argv[2] not in ("--check", "--apply", "--remove"):
        print(__doc__); sys.exit(2)
    tree, mode = sys.argv[1], sys.argv[2]
    pb_path = os.path.join(os.path.dirname(os.path.abspath(__file__)), "hook_shellopen_v68.put_back.json")
    pb = json.load(open(pb_path)) if os.path.isfile(pb_path) else {}
    # the PC layout: this tool in deliverables\SHELLOPEN_V68\ADD2\bat\, SHELLOPEN_V68's own tool (v1, it added line 1) in deliverables\SHELLOPEN_V68\bat\.
    # Its put_back.json 'before' = aboard.gd with neither line = 'master' here, when this tool never saw the file without line 1.
    v1 = os.path.normpath(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", "bat", "hook_shellopen_v68.put_back.json"))
    if "master" not in pb.get(REL, {}) and v1 != os.path.normpath(pb_path) and os.path.isfile(v1):
        b1 = json.load(open(v1)).get(REL, {}).get("before")
        if b1:
            pb.setdefault(REL, {})["master"] = b1; print("HOOK master sha %s from SHELLOPEN_V68's put-back (%s)" % (b1[:8], v1))
    s = scan(tree)
    print("HOOK %s %s%s" % (REL, s["state"], where(s) if "lines" in s else (": " + s.get("why", ""))))
    if mode == "--check":
        sys.exit(0 if s["state"] == "present" else (2 if s["state"] == "BAD" else 1))
    if s["state"] == "BAD":
        print("HOOK NOT CHANGED (BAD)"); sys.exit(2)
    lines = s["lines"]; before = sha(s["raw"]); e = pb.setdefault(REL, {})
    if not s["has1"] and not s["has2"]:
        e["master"] = before
    if mode == "--apply":
        if s["has1"] and s["has2"]:
            print("HOOK apply: nothing to do (both present)"); return
        # the lower line first, so the upper index stays right
        ops = sorted([(s["a"] + 1, s["ind"] + HOOK)] * (not s["has1"]) + [(s["a2"] + 1, s["ind2"] + HOOK2)] * (not s["has2"]), reverse=True)
        for i, l in ops:
            lines.insert(i, l)
    else:
        if not s["has1"] and not s["has2"]:
            print("HOOK remove: nothing to do (absent)"); return
        dl = sorted([s["a"] + 1] * s["has1"] + [s["a2"] + 1] * s["has2"], reverse=True)
        for i in dl:
            del lines[i]
    out = s["nl"].join(lines)
    open(s["path"], "wb").write(out)
    s2 = scan(tree)
    if mode == "--apply":
        e["before"] = before; e["after"] = sha(out)
        json.dump(pb, open(pb_path, "w"), indent=1)
        print("HOOK added (%s); now %s%s" % ("CRLF" if s["nl"] == b"\r\n" else "LF", s2["state"], where(s2)))
    else:
        cmpd = "not compared (no 'master' sha recorded: the tool never saw this file without the hook)" if "master" not in e else ("MATCHES" if e["master"] == sha(out) else "DIFFERS from")
        print("HOOK removed: file sha %s the file before any shellopen hook; now %s" % (cmpd, s2["state"]))
main()
