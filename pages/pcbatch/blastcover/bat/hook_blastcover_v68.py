"""BLASTCOVER_V68 hook lines (Claude2, 9 Dec 2026). Fiction: a video game. Touches only the 4 files below, one line each.
usage: python -I hook_blastcover_v68.py <TREE> --check | --apply | --remove
Each site: the player's damage call in a splash path (found by its exact text, once) and the `if <distance test>:` line right above it (within 12 lines).
--apply   that if line becomes  `if <distance test> and not load("res://fps/v68/blastcover/blastcover.gd").blocked(<game>, <blast>, <player>, "<label>"):   # ...`
          all 4 sites are checked first; if any is BAD nothing is changed. Safe to run twice. Keeps each file's line endings and bytes elsewhere.
          Writes hook_blastcover_v68.put_back.json next to this tool: each file's sha256 before and after.
--remove  the put-back: each hooked line back to the exact original if line (the file's sha256 is then compared with the 'before' sha, when known).
--check   per site: present / absent / BAD; exit 0 all present, 1 none present, 2 mixed or BAD."""
import sys, os, json, hashlib
SITES = [
    ("fps/v67/survival/surv.gd", 'game.vitals.damage(D * (1.0 - dp / R), "Dragonfly bomb")', "if dp <= R:", "game, at, pl", "bomb"),
    ("fps/v58/crew_v58.gd", 'g.vitals.damage(dmg * (1.0 - pd / r), "Plasma mortar" if plasma else "Shell")', "if pd < r:", "g, at, g.player", "shell"),
    ("fps/v58/foefire_v58.gd", 'game.vitals.damage(base * lerpf(1.0, edge, dp / radius), "Plasma grenade")', "if dp <= radius:", "game, pos, game.player", "grenade"),
    ("fps/v58/vehdmg_v58.gd", 'game.vitals.damage(D * fallp, "Vehicle explosion")', "if dp <= R:", "game, at, pl", "vehicle"),
]
MARK = b'blastcover.gd").blocked('
NOTE = "   # BLASTCOVER_V68 (blastcover_v68): no splash through a hull (off: false, as before)"
def hooked(cond, args, label):
    return '%s and not load("res://fps/v68/blastcover/blastcover.gd").blocked(%s, "%s"):%s' % (cond[:-1], args, label, NOTE)
def sha(b): return hashlib.sha256(b).hexdigest()
def scan(tree, site):
    rel, anchor, cond, args, label = site
    path = os.path.join(tree, *rel.split("/"))
    if not os.path.isfile(path):
        return {"rel": rel, "state": "BAD", "why": "file missing"}
    raw = open(path, "rb").read()
    nl = b"\r\n" if b"\r\n" in raw else b"\n"
    lines = raw.split(nl)
    anc = [i for i, l in enumerate(lines) if anchor.encode() in l]
    marks = [i for i, l in enumerate(lines) if MARK in l]
    if len(anc) != 1:
        return {"rel": rel, "state": "BAD", "why": "damage line found %d times" % len(anc)}
    a = anc[0]
    want_plain = cond.encode()
    want_hook = hooked(cond, args, label).encode()
    for i in range(a - 1, max(-1, a - 13), -1):
        s = lines[i].strip()
        if s == want_plain or s == want_hook:
            if len(marks) > 1 or (len(marks) == 1 and marks[0] != i):
                return {"rel": rel, "state": "BAD", "why": "a hook line elsewhere in the file"}
            ind = lines[i][:len(lines[i]) - len(lines[i].lstrip())]
            return {"rel": rel, "path": path, "raw": raw, "nl": nl, "lines": lines, "i": i, "ind": ind, "state": "present" if s == want_hook else "absent",
                    "plain": want_plain, "hook": want_hook, "line_no": i + 1}
    return {"rel": rel, "state": "BAD", "why": "no '%s' line within 12 lines above the damage line (line %d)" % (cond, a + 1)}
def main():
    if len(sys.argv) != 3 or sys.argv[2] not in ("--check", "--apply", "--remove"):
        print(__doc__); sys.exit(2)
    tree, mode = sys.argv[1], sys.argv[2]
    pb_path = os.path.join(os.path.dirname(os.path.abspath(__file__)), "hook_blastcover_v68.put_back.json")
    pb = json.load(open(pb_path)) if os.path.isfile(pb_path) else {}
    S = [scan(tree, s) for s in SITES]
    for s in S:
        print("HOOK %-26s %s%s" % (s["rel"], s["state"], (" (line %d)" % s["line_no"]) if "line_no" in s else (": " + s.get("why", ""))))
    bad = [s for s in S if s["state"] == "BAD"]
    npres = len([s for s in S if s["state"] == "present"])
    if mode == "--check":
        print("HOOKS %d/%d present%s" % (npres, len(S), " (BAD %d)" % len(bad) if bad else ""))
        sys.exit(0 if npres == len(S) else (1 if npres == 0 and not bad else 2))
    if bad:
        print("HOOKS NOT CHANGED: %d site(s) BAD" % len(bad)); sys.exit(2)
    changed = 0
    for s in S:
        if mode == "--apply" and s["state"] == "absent":
            before = sha(s["raw"]); s["lines"][s["i"]] = s["ind"] + s["hook"]
        elif mode == "--remove" and s["state"] == "present":
            before = sha(s["raw"]); s["lines"][s["i"]] = s["ind"] + s["plain"]
        else:
            continue
        out = s["nl"].join(s["lines"])
        open(s["path"], "wb").write(out)
        changed += 1
        e = pb.setdefault(s["rel"], {})
        if mode == "--apply":
            e["before"] = before; e["after"] = sha(out)
            print("HOOK %-26s added (line %d, %s)" % (s["rel"], s["line_no"], "CRLF" if s["nl"] == b"\r\n" else "LF"))
        else:
            ok = ("before" not in e) or e["before"] == sha(out)
            print("HOOK %-26s removed (line %d): file sha %s the one before --apply" % (s["rel"], s["line_no"], "MATCHES" if ok else ("DIFFERS from" if "before" in e else "not compared with")))
    if mode == "--apply":
        json.dump(pb, open(pb_path, "w"), indent=1)
    print("HOOKS %s: %d changed, %d/%d now present" % (mode[2:], changed, sum(1 for s in [scan(tree, x) for x in SITES] if s["state"] == "present"), len(SITES)))
main()
