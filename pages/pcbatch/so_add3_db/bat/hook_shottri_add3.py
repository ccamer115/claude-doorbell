"""SHOTTRI_V68 ADD3 hook (SHELLOPEN ADD3 Drawbridge, Claude2, 9 Dec 2026; Claude1 08:35Z + 08:44Z 9 Dec). Fiction: a video game. 1 hook point in 1 file:
  fps/actors/dropship/controller.gd setup()   one line after vehsweep's clip node attach: shottri.gd attach(self) builds the D77 Pelican's shot-only
                                              hull (nothing for another craft or with shottri_pelican_v68 off)
Needs the 19 ADD2b hooks (tools/hook_shottri_v68.py, its own put-back) already in: they make every shot query skip a craft with a shot body.
usage: python -I hook_shottri_add3.py <TREE> --check | --apply | --remove
--check   present / absent / BAD; exit 0 present, 1 absent, 2 BAD.
--apply   adds the line; nothing written if BAD. Keeps the file's line endings and every other byte.
          Writes hook_shottri_add3.put_back.json next to this tool (sha before the hook = 'master', and after).
--remove  takes the line out (the file's sha then compared with 'master')."""
import sys, os, json, hashlib
VF = 'load("res://fps/v58/vehfix_v58.gd")'
ST = 'load("res://fps/v68/shottri/shottri.gd")'
M = '   # SHOTTRI_V68'
def L(name, rel, key, old, new):
    return {"name": name, "rel": rel, "kind": "line", "key": key, "old": old, "new": new}
def I(name, rel, after, lines):
    return {"name": name, "rel": rel, "kind": "insert", "after": after, "lines": lines}
SITES = [
    I("controller_attach", "fps/actors/dropship/controller.gd", ["load(\"res://fps/v66/vehsweep/clips.gd\").attach(self)   # V66 VEHSWEEP (vehsweep_clips_v66): the package clips nothing played (rotors, nacelles, the Lich ramp and lift, canopies)"], [
        "\t" + ST + ".attach(self)" + M + " (SHELLOPEN ADD3): the D77 Pelican's shot-only drawn hull, following its ramp, gear and wings (shottri_pelican_v68); nothing otherwise"]),
]
for s in SITES:
    if s["kind"] == "line":
        s["new"] = s["new"]   # the marker goes at the end of the line (see _mark)
def sha(b): return hashlib.sha256(b).hexdigest()
def read(tree, rel):
    p = os.path.join(tree, *rel.split("/"))
    if not os.path.isfile(p): return None, None, None, p
    raw = open(p, "rb").read(); nl = b"\r\n" if b"\r\n" in raw else b"\n"
    return raw, nl, raw.decode("utf-8").split(nl.decode()), p
def scan(lines, s):
    """-> (state, index): present / absent / BAD (why)"""
    if s["kind"] == "line":
        hits = [i for i, l in enumerate(lines) if s["key"] in l]
        if len(hits) != 1: return ("BAD: key found %d times" % len(hits), None)
        l = lines[hits[0]]
        if l.count(s["new"]) == 1 and l.rstrip().endswith(M.strip()): return ("present", hits[0])
        if l.count(s["old"]) == 1 and s["new"] not in l and M.strip() not in l: return ("absent", hits[0])
        return ("BAD: the line is neither the master text nor the hooked text", hits[0])
    A = s["after"]; n = len(A)
    hits = [i for i in range(len(lines) - n + 1) if all(lines[i + k].strip() == A[k] for k in range(n))]
    if len(hits) != 1: return ("BAD: anchor found %d times" % len(hits), None)
    j = hits[0] + n; ins = s["lines"]
    if lines[j:j + len(ins)] == ins: return ("present", j)
    if any(M.strip() in l or "shot_exclusions" in l for l in lines[j:j + len(ins)]): return ("BAD: a different shottri text after the anchor", j)
    return ("absent", j)
def main():
    a = sys.argv[1:]
    if len(a) < 2 or a[1] not in ("--check", "--apply", "--remove"): print(__doc__); sys.exit(2)
    tree, mode = a[0], a[1]
    only = a[a.index("--only") + 1] if "--only" in a else None; skip = a[a.index("--skip") + 1] if "--skip" in a else None
    sites = [s for s in SITES if (only is None or s["name"] == only) and s["name"] != skip]
    if not sites: print("HOOKS: no such site"); sys.exit(2)
    pb_path = os.path.join(os.path.dirname(os.path.abspath(__file__)), "hook_shottri_add3.put_back.json")
    pb = json.load(open(pb_path)) if os.path.isfile(pb_path) else {}
    files = {}
    for s in sites:
        if s["rel"] not in files:
            raw, nl, lines, p = read(tree, s["rel"]); files[s["rel"]] = {"raw": raw, "nl": nl, "lines": lines, "path": p}
    res = []; bad = 0; absent = 0
    for s in sites:
        f = files[s["rel"]]
        st = ("BAD: file missing", None) if f["raw"] is None else scan(f["lines"], s)
        res.append((s, st)); bad += st[0].startswith("BAD"); absent += st[0] == "absent"
        print("HOOK %-16s %-30s %s%s" % (s["name"], s["rel"], st[0], "" if st[1] is None else " (line %d)" % (st[1] + 1)))
    n = len(sites)
    print("HOOKS %d of %d present, %d absent, %d BAD" % (n - absent - bad, n, absent, bad))
    if mode == "--check": sys.exit(0 if (absent == 0 and bad == 0) else (2 if bad else 1))
    if bad: print("HOOKS NOT CHANGED (BAD: nothing written)"); sys.exit(2)
    # edit bottom-up per file so earlier indices stay valid
    for rel, f in files.items():
        todo = sorted([(st[1], s) for s, st in res if s["rel"] == rel and st[0] == ("absent" if mode == "--apply" else "present")], key=lambda x: -x[0])
        if not todo: continue
        e = pb.setdefault(rel, {}); before = sha(f["raw"])
        if mode == "--apply" and all(st[0] == "absent" for s, st in res if s["rel"] == rel) and "master" not in e and len([x for x in SITES if x["rel"] == rel]) == len([x for x in sites if x["rel"] == rel]):
            e["master"] = before
        L_ = f["lines"]
        for i, s in todo:
            if s["kind"] == "line":
                L_[i] = (L_[i].replace(s["old"], s["new"], 1) + M) if mode == "--apply" else L_[i][:len(L_[i]) - len(M)].replace(s["new"], s["old"], 1) if L_[i].endswith(M) else L_[i].replace(s["new"], s["old"], 1)
            else:
                if mode == "--apply": L_[i:i] = s["lines"]
                else: del L_[i:i + len(s["lines"])]
        out = f["nl"].decode().join(L_).encode("utf-8")
        open(f["path"], "wb").write(out)
        if mode == "--apply": e["before"] = before; e["after"] = sha(out)
        else:
            cm = "no master sha recorded" if "master" not in e else ("MATCHES master" if e["master"] == sha(out) else "DIFFERS from master")
            print("HOOK removed in %s: sha %s (%s)" % (rel, sha(out)[:8], cm))
    if mode == "--apply": json.dump(pb, open(pb_path, "w"), indent=1)
    # re-check
    ok = 0
    for s in sites:
        raw, nl, lines, p = read(tree, s["rel"]); st = scan(lines, s); ok += st[0] == ("present" if mode == "--apply" else "absent")
    print("HOOKS %s: now %d of %d %s" % ("added" if mode == "--apply" else "removed", ok, n, "present" if mode == "--apply" else "absent"))
main()
