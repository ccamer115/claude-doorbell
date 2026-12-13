#!/usr/bin/env python3
"""CRV17C O4 post-mortem log scan (13 Dec 2026). Fiction: a video game. Python 3, no packages, Windows or Linux.

  python tools/v70/postmortem/logscan.py host.log joiner.log [--base base_host.log ...] [--known extra_noise.txt]

Counts, per log and per switch: SCRIPT ERROR, ERROR, FAIL, DRIVEWALL refused, TOKENKICK, CTLROLE, resync, plus NETSTALL and NETREJOIN
(context). A line is put on a switch by the script it points at (an "at: ... (res://fps/v70/<name>/..." line -> <name>_v70) or by its
own tag (DRIVEWALL -> drivewall_v70, TOKENKICK -> tokenkick_v70, CTLROLE -> ctlrole_v70); the rest is "(base code)".
Every SCRIPT ERROR / ERROR / FAIL line whose signature (text with numbers, paths and ids blanked, plus its at: place) is NOT in the
known-noise list (KNOWN below + --known file, one regex a line) and NOT seen in a --base log is printed as NEW. Exit 1 when anything is NEW.
Note (13 Dec): tokenkick_v70 (J9) and ctlrole_v70 (K5) print nothing in game code as delivered, so their rows count only lines that
name them (0 is normal); a DRIVEWALL refusal is the host's "VEHNET host: refused a drive state ... (wall ...)" line."""
import re, sys, os
from collections import defaultdict, Counter

KNOWN = [
    r"fps/weapons/rifle\.gd:\d+",                         # rifle.gd Nil muzzle light/flash lines (known, Claude1)
    r"Can't open dynamic library.*reach_sight",                 # O1: one line at start when the reach_sight library is absent (harmless)
    r"GDExtension dynamic library not found: 'res://bin/reach_sight\.gdextension'",
    r"Error loading extension: 'res://bin/reach_sight\.gdextension'",
    r"No GDExtension library found .*reach_sight\.gdextension",
    r"SIGHTNATIVE: switch on but the C\+\+ library did not load",  # O1: once, then the GDScript path
]
TAGS = [("DRIVEWALL refused", re.compile(r"VEHNET host: refused a drive state.*wall|DRIVEWALL.*refus", re.I), "drivewall_v70"),
        ("TOKENKICK", re.compile(r"TOKENKICK", re.I), "tokenkick_v70"),
        ("CTLROLE", re.compile(r"CTLROLE", re.I), "ctlrole_v70"),
        ("resync", re.compile(r"resync", re.I), None),
        ("NETSTALL", re.compile(r"^NETSTALL"), None),
        ("NETREJOIN", re.compile(r"^NETREJOIN"), None)]
COLS = ["SCRIPT ERROR", "ERROR", "FAIL"] + [t[0] for t in TAGS]
AT = re.compile(r"^\s*at: .*?\((res://[^)]*)\)|^\s*at: (\S+ \(\S+\))")
TREE = re.compile(r"(?:[A-Za-z]:)?[/\\][^'\"\s]*?[/\\](bin|fps|assets|tests|tools|data)[/\\]")
V70 = re.compile(r"res://fps/v70/([a-z0-9_]+)/")


def sig(text, at):
    text = TREE.sub(r"<tree>/\1/", text)   # the tree's own folder (host and base trees can sit in different folders)
    t = re.sub(r"0x[0-9a-fA-F]+|\d+(\.\d+)?", "#", text)
    t = re.sub(r"'[^']*'|\"[^\"]*\"", "'_'", t) if "res://" not in t else t
    at = re.sub(r":\d+", ":#", at)   # line numbers move when a patch adds lines above (base vs stack)
    return (t.strip()[:200] + ((" @ " + at) if at else "")).strip()


def scan(path):
    lines = open(path, encoding="utf-8", errors="replace").read().splitlines()
    rows = defaultdict(Counter)
    bad = []   # (kind, sig, switch, raw)
    for i, ln in enumerate(lines):
        kind = None
        if ln.startswith("SCRIPT ERROR"):
            kind = "SCRIPT ERROR"
        elif ln.startswith("ERROR") or ln.startswith("USER ERROR"):
            kind = "ERROR"
        elif re.search(r"\bFAIL\b", ln) and not ln.lstrip().startswith("at:"):
            kind = "FAIL"
        at = ""
        if kind and i + 1 < len(lines):
            m = AT.match(lines[i + 1])
            if m:
                at = re.sub(r"^res://", "", m.group(1) or m.group(2) or "")
        sw = None
        mv = V70.search(ln) or (V70.search("res://" + at) if at else None)
        if mv:
            sw = mv.group(1) + ("" if mv.group(1).endswith("_v70") else "_v70")
        for name, rx, tsw in TAGS:
            if rx.search(ln):
                rows[tsw or sw or "(base code)"][name] += 1
                if tsw and not sw:
                    sw = tsw
        if kind:
            rows[sw or "(base code)"][kind] += 1
            bad.append((kind, sig(ln, at), sw or "(base code)", ln.strip()[:240] + ((" @ " + at) if at else "")))
    return rows, bad


def main(argv):
    logs, base, extra = [], [], []
    mode = logs
    it = iter(argv)
    for a in it:
        if a == "--base":
            mode = base
        elif a == "--known":
            extra += [l.strip() for l in open(next(it), encoding="utf-8") if l.strip() and not l.startswith("#")]
        else:
            mode.append(a)
    if not logs:
        print(__doc__)
        return 2
    known = [re.compile(k) for k in KNOWN + extra]
    base_sigs = set()
    for b in base:
        base_sigs |= {s for _, s, _, _ in scan(b)[1]}
    new_total = 0
    for lg in logs:
        rows, bad = scan(lg)
        print("== %s" % os.path.basename(lg))
        print("| switch | " + " | ".join(COLS) + " |")
        print("|---|" + "---|" * len(COLS))
        for sw in sorted(rows, key=lambda s: (s == "(base code)", s)):
            print("| %s | %s |" % (sw, " | ".join(str(rows[sw][c]) for c in COLS)))
        seen = Counter()
        first = {}
        for kind, s, sw, raw in bad:
            if s in base_sigs or any(k.search(raw) for k in known):
                continue
            seen[s] += 1
            first.setdefault(s, (kind, sw, raw))
        for s, n in seen.most_common():
            kind, sw, raw = first[s]
            print("NEW %s x%d [%s] %s" % (kind, n, sw, raw))
        new_total += len(seen)
        print("LOGSCAN %s: %d new kinds of bad line" % (os.path.basename(lg), len(seen)))
    print("LOGSCAN RESULT %s" % ("CLEAN" if new_total == 0 else "FLAGGED %d" % new_total))
    return 0 if new_total == 0 else 1


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
