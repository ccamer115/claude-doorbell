#!/usr/bin/env python3
"""CRV17C CC2 cut-day bisect kit (Claude2, 13 Dec 2026). Fiction: a video game. Python 3, no packages. Works on the PC (python) and in Git Bash.

Find which V70 switch of the cut causes a new bug, by halving: each round turns OFF half of the switches still suspected (env
REACH_<NAME>=off, the same lines PLAY_SAFE.bat uses), you play the 10 s repro, and say whether the bug is still there.

  python bisect.py lookup "<what you saw>"        which switches can this be (ranked), and which group to start with
  python bisect.py start [--group net,flight] [--only a,b,c] [--no-proof]   round 0 = ALL suspects off (proves it is a switch at all)
  python bisect.py gone                          the bug did NOT happen this round   (the culprit is among the switches that were OFF)
  python bisect.py still                         the bug DID happen this round        (the culprit is among the switches left ON)
  python bisect.py status | undo | check <PLAY_SAFE.bat> | list

Each round writes BISECT_ROUND.bat (Windows: sets the offs, then runs PLAY.bat with your arguments) and BISECT_ROUND.env (bash: `env $(cat
BISECT_ROUND.env) <godot ...>`) next to this file, and prints the one line to run. State: bisect_state.json next to this file.
Rules: one culprit switch assumed. A switch is never turned off while a switch that needs it (column `needs`) stays on in the other half, so
turning off a parent can't wrongly hide a child's bug (a child goes off first; that is safe). Worst case rounds = 1 (round 0) + ceil(log2(suspects)); all 58 = 1 + 6.
"""
import json, math, os, re, sys

HERE = os.path.dirname(os.path.abspath(__file__))
TSV = os.path.join(HERE, "switches.tsv")
STATE = os.environ.get("BISECT_STATE", os.path.join(HERE, "bisect_state.json"))
OUT = os.environ.get("BISECT_OUT", HERE)
GROUP_ORDER = ["flight", "ground", "net", "survival", "load", "terrain"]


def table():
    rows = []
    for l in open(TSV, encoding="utf-8"):
        if l.startswith("#") or not l.strip():
            continue
        c = l.rstrip("\n").split("\t")
        c += [""] * (6 - len(c))
        rows.append({"name": c[0], "group": c[1], "item": c[2], "needs": c[3], "what": c[4], "words": c[5],
                     "env": "REACH_" + c[0].upper()})
    return rows


def env_of(name):
    return "REACH_" + name.upper()


def blocks(names, rows):
    """keep a switch next to the switch it needs: [[parent, child...], [x], ...] in group order"""
    by = {r["name"]: r for r in rows}
    order = sorted(names, key=lambda n: (GROUP_ORDER.index(by[n]["group"]) if by[n]["group"] in GROUP_ORDER else 99, [r["name"] for r in rows].index(n)))
    root = {}
    for n in order:
        p = n
        while by[p]["needs"] and by[p]["needs"] in by and by[p]["needs"] in names:
            p = by[p]["needs"]
        root.setdefault(p, []).append(n)
    out, seen = [], set()
    for n in order:
        p = n
        while by[p]["needs"] and by[p]["needs"] in by and by[p]["needs"] in names:
            p = by[p]["needs"]
        if p not in seen:
            seen.add(p)
            out.append(sorted(root[p], key=lambda x: 0 if x == p else 1))
    return out


def split(names, rows):
    """first half (to turn OFF) and the rest. Within a block the switches that need another come BEFORE it, so a half never turns a
    parent off while its child stays on the other side (a child off alone is safe: the parent keeps working). Exact halves."""
    flat = [n for b in blocks(names, rows) for n in (b[1:] + b[:1])]
    k = len(flat) // 2
    return flat[:k], flat[k:]


def load():
    return json.load(open(STATE)) if os.path.exists(STATE) else None


def save(s):
    json.dump(s, open(STATE, "w"), indent=1)


def write_round(s, rows):
    off = s["off"]
    lines = ["@echo off", "rem CRV17C CC2 bisect round %d: %d switch(es) OFF, %d suspects left. Fiction: a video game." % (s["round"], len(off), len(s["suspects"])),
             "setlocal"]
    lines += ['set "%s=off"' % env_of(n) for n in off]
    lines += ['call "%~dp0PLAY.bat" %*', "endlocal"]
    open(os.path.join(OUT, "BISECT_ROUND.bat"), "w", newline="\r\n").write("\n".join(lines) + "\n")
    open(os.path.join(OUT, "BISECT_ROUND.env"), "w").write(" ".join("%s=off" % env_of(n) for n in off) + "\n")


def show(s, rows):
    by = {r["name"]: r for r in rows}
    if s.get("done"):
        print("BISECT DONE after %d round(s): %s" % (s["round"], s["done"]))
        return
    left = len(s["suspects"])
    more = (math.ceil(math.log2(left)) if left > 1 else 0) - (1 if s["round"] > 0 else 0)
    print("BISECT round %d: %d OFF this round, %d suspects, at most %d more round(s) after this one" % (s["round"], len(s["off"]), left, max(0, more)))
    print("  OFF now: " + ", ".join(s["off"]))
    print("  RUN:  BISECT_ROUND.bat   (copy it beside PLAY.bat; or bash: env $(cat BISECT_ROUND.env) <your play command>)")
    print("  THEN: python bisect.py gone    if the bug did not happen  |  python bisect.py still    if it did")
    groups = sorted({by[n]["group"] for n in s["off"]})
    print("  repro for this round: bisect.md, groups " + ", ".join(groups))


def next_round(s, rows):
    if len(s["suspects"]) == 1:
        s["done"] = s["suspects"][0]
        s["off"] = []
        save(s)
        r = {x["name"]: x for x in rows}[s["done"]]
        print("BISECT DONE after %d round(s): culprit %s (%s, %s) -> set \"%s=off\" in the cut's bats; %s" % (s["round"], s["done"], r["group"], r["item"], r["env"], r["what"]))
        return
    a, _ = split(s["suspects"], rows)
    s["round"] += 1
    s["off"] = a
    save(s)
    write_round(s, rows)
    show(s, rows)


def lookup(text, rows):
    stop = {"the", "a", "an", "on", "in", "of", "to", "is", "it", "and", "or", "at", "my", "i", "after", "with", "from", "when", "was", "not", "no", "too"}
    words = set(re.findall(r"[a-z0-9]+", text.lower())) - stop
    scored = []
    for r in rows:
        w = set(re.findall(r"[a-z0-9]+", (r["words"] + " " + r["what"]).lower()))
        hit = len(words & w)
        if hit:
            scored.append((hit, r))
    scored.sort(key=lambda x: (-x[0], GROUP_ORDER.index(x[1]["group"])))
    if not scored:
        print("LOOKUP no switch mentions those words: start with all suspects (python bisect.py start)")
        return
    g = {}
    for h, r in scored:
        g[r["group"]] = g.get(r["group"], 0) + h
    for h, r in scored[:12]:
        print("LOOKUP %d  %-22s %-8s %-16s %s" % (h, r["name"], r["group"], r["item"], r["what"]))
    best = sorted(g, key=lambda k: -g[k])
    top = [r["name"] for h, r in scored[:8] if h * 2 >= scored[0][0]]
    print("LOOKUP start with: python bisect.py start --only %s   (or --group %s)" % (",".join(top), best[0]))


def main(a):
    rows = table()
    names = [r["name"] for r in rows]
    cmd = a[0] if a else "help"
    if cmd in ("help", "-h", "--help"):
        print(__doc__)
        return 0
    if cmd == "list":
        for r in rows:
            print("%-22s %-8s %-16s %s" % (r["name"], r["group"], r["item"], r["what"]))
        print("%d switches; worst case all = 1 + %d rounds" % (len(rows), math.ceil(math.log2(len(rows)))))
        for gname in GROUP_ORDER:
            n = sum(1 for r in rows if r["group"] == gname)
            print("  group %-8s %2d switches -> 1 + %d rounds" % (gname, n, math.ceil(math.log2(n)) if n > 1 else 0))
        return 0
    if cmd == "lookup":
        lookup(" ".join(a[1:]), rows)
        return 0
    if cmd == "check":
        t = open(a[1], encoding="utf-8", errors="replace").read()
        bad = [r["env"] for r in rows if not re.search(r'set\s+"%s=off"' % r["env"], t, re.I)]
        print("CHECK %d switches, %d without a PLAY_SAFE off line: %s" % (len(rows), len(bad), ", ".join(bad) or "-"))
        return 1 if bad else 0
    if cmd == "start":
        sus = names
        if "--group" in a:
            gs = a[a.index("--group") + 1].split(",")
            sus = [r["name"] for r in rows if r["group"] in gs]
        if "--only" in a:
            want = a[a.index("--only") + 1].split(",")
            unknown = [w for w in want if w not in names]
            if unknown:
                print("BISECT unknown switch(es): " + ", ".join(unknown))
                return 2
            sus = [n for n in names if n in want]
        # a suspect's parent comes along (turning the parent off also turns the child's feature off)
        by = {r["name"]: r for r in rows}
        for n in list(sus):
            p = by[n]["needs"]
            while p and p in by and p not in sus:
                sus.append(p)
                p = by[p]["needs"]
        s = {"round": 0, "suspects": [n for n in names if n in sus], "off": [n for n in names if n in sus], "history": [], "done": ""}
        save(s)
        if "--no-proof" in a:
            print("BISECT %d suspects, proof round skipped" % len(s["suspects"]))
            s["history"].append({"round": 0, "suspects": s["suspects"], "off": s["off"], "answer": "skipped"})
            next_round(s, rows)
            return 0
        write_round(s, rows)
        print("BISECT round 0 (proof): ALL %d suspects OFF. If the bug still happens, it is NOT one of these switches (base code, diff-03's"
              " unswitched part, main 895bbfae, or data): stop and say so." % len(s["suspects"]))
        show(s, rows)
        return 0
    s = load()
    if s is None:
        print("BISECT no bisect running: python bisect.py start")
        return 2
    if cmd == "status":
        show(s, rows)
        print("  history: " + json.dumps(s["history"]))
        return 0
    if cmd == "undo":
        if not s["history"]:
            print("BISECT nothing to undo")
            return 2
        h = s["history"].pop()
        s.update({"round": h["round"], "suspects": h["suspects"], "off": h["off"], "done": ""})
        save(s)
        write_round(s, rows)
        show(s, rows)
        return 0
    if cmd in ("gone", "still"):
        if s.get("done"):
            show(s, rows)
            return 0
        s["history"].append({"round": s["round"], "suspects": s["suspects"], "off": s["off"], "answer": cmd})
        if s["round"] == 0:
            if cmd == "still":
                s["done"] = "NOT A SWITCH (the bug happens with every suspect off)"
                save(s)
                print("BISECT DONE: the bug happens with all %d suspects OFF, so it is not one of them." % len(s["suspects"]))
                return 0
        else:
            off = set(s["off"])
            s["suspects"] = [n for n in s["suspects"] if (n in off) == (cmd == "gone")]
        next_round(s, rows)
        return 0
    print(__doc__)
    return 2


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
