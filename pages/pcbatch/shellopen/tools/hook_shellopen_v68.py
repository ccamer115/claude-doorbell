"""SHELLOPEN_V68 hook line (Claude2, 9 Dec 2026). Fiction: a video game. Touches one file, one line: fps/v66/craftw1/aboard.gd.
usage: python -I hook_shellopen_v68.py <TREE> --check | --apply | --remove
The anchor: the line `ramp_open = want` (exactly once in the file, right under `if want != ramp_open:`) in aboard.gd's ramp toggle.
--apply   adds right under it, same indent:
          load("res://fps/v68/shellopen/shellopen.gd").ramp(craft, want, anim)   # SHELLOPEN_V68 ...
          Safe to run twice. Keeps the file's line endings and every other byte. Writes hook_shellopen_v68.put_back.json next to this tool (sha before/after).
--remove  the put-back: takes that line out again (the file's sha256 is then compared with the 'before' sha, when known).
--check   present / absent / BAD; exit 0 present, 1 absent, 2 BAD. BAD = no change is made by --apply/--remove."""
import sys, os, json, hashlib
REL = "fps/v66/craftw1/aboard.gd"
ANCHOR = b"ramp_open = want"
ABOVE = b"if want != ramp_open:"
CALL = b'load("res://fps/v68/shellopen/shellopen.gd").ramp(craft, want, anim)'
HOOK = CALL + b"   # SHELLOPEN_V68 (shellopen_v68): ramp down = the shell cut to the drawn opening; ramp up = the shell as before (both at the ramp clip's midpoint)"
def sha(b): return hashlib.sha256(b).hexdigest()
def scan(tree):
    path = os.path.join(tree, *REL.split("/"))
    if not os.path.isfile(path):
        return {"state": "BAD", "why": "file missing"}
    raw = open(path, "rb").read()
    nl = b"\r\n" if b"\r\n" in raw else b"\n"
    lines = raw.split(nl)
    anc = [i for i, l in enumerate(lines) if l.strip() == ANCHOR]
    calls = [i for i, l in enumerate(lines) if CALL in l]
    if len(anc) != 1:
        return {"state": "BAD", "why": "'ramp_open = want' found %d times" % len(anc)}
    a = anc[0]
    if a == 0 or lines[a - 1].strip() != ABOVE:
        return {"state": "BAD", "why": "the line above 'ramp_open = want' (line %d) is not 'if want != ramp_open:'" % (a + 1)}
    ind = lines[a][:len(lines[a]) - len(lines[a].lstrip())]
    if not calls:
        return {"state": "absent", "path": path, "raw": raw, "nl": nl, "lines": lines, "a": a, "ind": ind, "line_no": a + 1}
    if calls == [a + 1] and lines[a + 1].strip() == HOOK:
        return {"state": "present", "path": path, "raw": raw, "nl": nl, "lines": lines, "a": a, "ind": ind, "line_no": a + 2}
    return {"state": "BAD", "why": "a shellopen call at line(s) %s, not (only) right under 'ramp_open = want'" % [c + 1 for c in calls]}
def main():
    if len(sys.argv) != 3 or sys.argv[2] not in ("--check", "--apply", "--remove"):
        print(__doc__); sys.exit(2)
    tree, mode = sys.argv[1], sys.argv[2]
    pb_path = os.path.join(os.path.dirname(os.path.abspath(__file__)), "hook_shellopen_v68.put_back.json")
    pb = json.load(open(pb_path)) if os.path.isfile(pb_path) else {}
    s = scan(tree)
    print("HOOK %s %s%s" % (REL, s["state"], (" (line %d)" % s["line_no"]) if "line_no" in s else (": " + s.get("why", ""))))
    if mode == "--check":
        sys.exit({"present": 0, "absent": 1}.get(s["state"], 2))
    if s["state"] == "BAD":
        print("HOOK NOT CHANGED (BAD)"); sys.exit(2)
    lines = s["lines"]
    if mode == "--apply" and s["state"] == "absent":
        before = sha(s["raw"]); lines.insert(s["a"] + 1, s["ind"] + HOOK)
    elif mode == "--remove" and s["state"] == "present":
        before = sha(s["raw"]); del lines[s["a"] + 1]
    else:
        print("HOOK %s: nothing to do (%s)" % (mode[2:], s["state"])); return
    out = s["nl"].join(lines)
    open(s["path"], "wb").write(out)
    e = pb.setdefault(REL, {})
    if mode == "--apply":
        e["before"] = before; e["after"] = sha(out)
        json.dump(pb, open(pb_path, "w"), indent=1)
        print("HOOK added (line %d, %s); now %s" % (s["a"] + 2, "CRLF" if s["nl"] == b"\r\n" else "LF", scan(tree)["state"]))
    else:
        cmpd = "not compared with (no put_back.json from --apply)" if "before" not in e else ("MATCHES" if e["before"] == sha(out) else "DIFFERS from")
        print("HOOK removed (line %d): file sha %s the one before --apply; now %s" % (s["a"] + 2, cmpd, scan(tree)["state"]))
main()
