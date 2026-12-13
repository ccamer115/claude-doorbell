#!/usr/bin/env python3
"""make_playsafe.py (CRV17C P1): regenerate PLAY_SAFE.bat's V70 off lines from the tree and diff them against a PLAY_SAFE.bat.
Fiction: a video game. Tooling only, read-only.

  python3 -I make_playsafe.py --tree <cut tree> --bat <PLAY_SAFE.bat> [--out <file for the generated lines>] [--exempt flag ...]

Switches = every key under "flags" in data/v70/*.json, plus every *_v70 flag key in any other data/**/*.json. Env name = REACH_<KEY upper case>.
Reader check (static): the env name appears literally in a .gd under fps/ or sim/ or client/, OR a .gd that names that json file
composes "REACH_" + ... (the house reader pattern: crv.gd, c2b/flags.gd, survremote.gd ...). No reader = the switch can't be turned
off by env at all (RED).
Verdicts per switch: OK (bat sets it off), OK_DEFAULT_OFF (data default false, no line needed), MISSING (default ON, no off line), EXEMPT_OK / EXEMPT_BAD (an exempt switch must NOT be off: default
brainsafe_v70, which makes PLAY_SAFE's REACH_BRAINTHREADS_V66=off really stop the pool), NOREADER.
Also: STRAY = a set "REACH_*_V70=off" line in the bat whose env no tree code reads (a wrong or retired name).
Exit 0 = no MISSING / NOREADER / EXEMPT_BAD / STRAY. Prints "MAKEPLAYSAFE RESULT PASS|RED".
"""
import argparse, json, os, re, sys

CODE_DIRS = ("fps", "sim", "client", "tools", "tests")   # tests only count for STRAY (a gauge-only env is still a real name)
GAME_DIRS = ("fps", "sim", "client")


def gd_files(tree, dirs):
    for d in dirs:
        for root, _, files in os.walk(os.path.join(tree, d)):
            for f in files:
                if f.endswith(".gd"):
                    yield os.path.join(root, f)


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--tree", required=True)
    ap.add_argument("--bat", required=True)
    ap.add_argument("--out")
    ap.add_argument("--exempt", nargs="*", default=["brainsafe_v70"])
    a = ap.parse_args()
    tree = os.path.abspath(a.tree)
    flags = {}   # flag -> (json rel path, default)
    ddir = os.path.join(tree, "data", "v70")
    for f in sorted(os.listdir(ddir)):
        if not f.endswith(".json"):
            continue
        try:
            d = json.load(open(os.path.join(ddir, f), encoding="utf-8"))
        except Exception as e:
            print("MAKEPLAYSAFE WARN %s does not parse: %s" % (f, e))
            continue
        fl = d.get("flags") if isinstance(d, dict) else None
        if isinstance(fl, dict):
            for k, v in fl.items():
                if not k.startswith("_"):
                    flags[k] = ("data/v70/" + f, v)
    # V70 switches that live in older data files (cutsync_v70, edgecapsbuilt_v70 ...): any *_v70 key under "flags" anywhere in data/
    for root, _, files in os.walk(os.path.join(tree, "data")):
        if os.path.abspath(root) == os.path.abspath(ddir):
            continue
        for f in files:
            if not f.endswith(".json"):
                continue
            try:
                d = json.load(open(os.path.join(root, f), encoding="utf-8"))
            except Exception:
                continue
            fl = d.get("flags") if isinstance(d, dict) else None
            if isinstance(fl, dict):
                rel = os.path.relpath(os.path.join(root, f), tree).replace(os.sep, "/")
                for k, v in fl.items():
                    if k.endswith("_v70") and k not in flags:
                        flags[k] = (rel, v)
    texts = {}
    for p in gd_files(tree, CODE_DIRS):
        try:
            texts[p] = open(p, encoding="utf-8", errors="replace").read()
        except OSError:
            pass
    game = {p: t for p, t in texts.items() if os.path.relpath(p, tree).split(os.sep)[0] in GAME_DIRS}
    alltxt = "\n".join(texts.values())
    gametxt = "\n".join(game.values())
    # composed readers: game files that name a data/v70 json and compose "REACH_" + ...
    composed_json = set()
    for p, t in game.items():
        if re.search(r'"REACH_"\s*\+', t):
            for m in re.finditer(r'(data/v[0-9]+/[A-Za-z0-9_/]+\.json)', t):
                composed_json.add(m.group(1))
    bat_lines = open(a.bat, encoding="utf-8", errors="replace").read().splitlines()
    off = {}
    for ln in bat_lines:
        m = re.match(r'\s*set\s+"?(REACH_[A-Z0-9_]+)=([^"\r]*)"?\s*$', ln, re.I)
        if m:
            off[m.group(1).upper()] = m.group(2).strip().lower()
    rows, bad, gen = [], 0, []
    for k in sorted(flags):
        env = "REACH_" + k.upper()
        src, dflt = flags[k]
        reader = "literal" if env in gametxt else ("composed" if src in composed_json else "")
        val = off.get(env)
        if not reader:
            v = "NOREADER"
        elif k in a.exempt:
            v = "EXEMPT_OK" if val != "off" else "EXEMPT_BAD"
        elif val == "off":
            v = "OK"
        elif dflt is False:
            v = "OK_DEFAULT_OFF" if val in (None, "off") else "INFO_BAT_SETS_%s" % val.upper()   # already off unless the bat turns it on
        else:
            v = "MISSING"
        if k not in a.exempt and dflt is not False:
            gen.append('set "%s=off"' % env)
        if v in ("NOREADER", "EXEMPT_BAD", "MISSING"):
            bad += 1
        rows.append((k, env, "default " + ("ON" if dflt is True else ("OFF" if dflt is False else str(dflt))), reader or "-", v, src))
    for k, env, d, r, v, src in rows:
        print("MAKEPLAYSAFE %-28s %-32s %-11s %-8s %s" % (k, env, d, r, v))
    known = {"REACH_" + k.upper() for k in flags}
    for env, val in sorted(off.items()):
        if env.endswith("_V70") and val == "off" and env not in known and env not in alltxt:
            print("MAKEPLAYSAFE %-28s %-32s %-11s %-8s %s" % ("(bat line)", env, "-", "-", "STRAY (no code reads it)"))
            bad += 1
    if a.out:
        with open(a.out, "w", encoding="utf-8", newline="\r\n") as f:
            f.write("rem V70 switches off (generated by make_playsafe.py from data/v70/*.json; exempt: %s)\n" % ", ".join(a.exempt))
            f.write("\n".join(gen) + "\n")
    print("MAKEPLAYSAFE RESULT %s: %d switches, %d problem(s)" % ("PASS" if bad == 0 else "RED", len(flags), bad))
    return 0 if bad == 0 else 1


if __name__ == "__main__":
    sys.exit(main())
