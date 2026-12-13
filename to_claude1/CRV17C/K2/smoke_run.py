#!/usr/bin/env python3
"""CRV17C K2 cut-day smoke runner (Claude2, 13 Dec 2026). Fiction: a video game. Windows or Linux, Python 3, no packages.

Runs tests/k2smoke/smoke.gd (menu / desert 60 s / survival 5 min) with the REACH_* set lines of a .bat, then counts the bad lines in the log:
SCRIPT ERROR, Parse Error, missing resources (Cannot open file / Failed loading resource / No loader found / file not found).
  python -I smoke_run.py --godot <godot exe> --tree <source tree> --bat <PLAY.bat or PLAY_SAFE.bat> --out <dir> [--stages menu,desert,survival]
                         [--base-out <dir of the same run on the base tree>]
Verdict per stage: PASS = the stage printed SMOKE-<STAGE>: DONE, exit 0, and 0 bad lines (or, with --base-out, no bad line that the base log lacks).
Exit 0 all PASS, 1 any FAIL.
"""
import argparse, collections, os, re, subprocess, sys

BAD = re.compile(r"SCRIPT ERROR|Parse Error|Cannot open file|Failed loading resource|No loader found|file not found")
SECS = {"menu": 1500, "desert": 1500, "survival": 3300}


def bat_env(path):
    env = {}
    for ln in open(path, encoding="utf-8", errors="replace"):
        m = re.match(r'^\s*set\s+"?(REACH_[A-Za-z0-9_]+)=([^"\r\n]*)"?\s*$', ln, re.I)
        if m and "%" not in m.group(2):
            env[m.group(1)] = m.group(2)
    return env


def bad_lines(log):
    c = collections.Counter()
    lines = open(log, encoding="utf-8", errors="replace").read().splitlines()
    tree = next((l.split("TREE=", 1)[1].strip() for l in lines if l.startswith("TREE=")), "")
    if tree:   # the tree's own folder is not part of a line's identity (base and stack trees sit in different folders)
        lines = [l.replace(tree.replace("\\", "/"), "<TREE>").replace(tree, "<TREE>") for l in lines]
    for i, l in enumerate(lines):
        if BAD.search(l):
            k = re.sub(r"\d+", "#", l.strip())[:220]
            if "SCRIPT ERROR" in l and i + 1 < len(lines):
                k += " || " + re.sub(r"\d+", "#", lines[i + 1].strip())[:150]
            c[k] += 1
    return c


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--godot", required=True); ap.add_argument("--tree", required=True); ap.add_argument("--bat", required=True)
    ap.add_argument("--out", required=True); ap.add_argument("--stages", default="menu,desert,survival"); ap.add_argument("--base-out", default="")
    a = ap.parse_args()
    os.makedirs(a.out, exist_ok=True)
    env = dict(os.environ); env.update(bat_env(a.bat)); env["REACH_NOGRAB"] = "1"
    allok = True
    for st in a.stages.split(","):
        log = os.path.join(a.out, "smoke_%s.log" % st)
        cmd = [a.godot, "--headless", "--fixed-fps", "60", "--audio-driver", "Dummy", "--path", a.tree, "--script", "res://tests/k2smoke/smoke.gd", "--", "--stage=" + st]
        with open(log, "wb") as f:
            f.write(("TREE=" + os.path.abspath(a.tree) + "\n").encode())
            f.flush()
            try:
                rc = subprocess.run(cmd, cwd=a.tree, env=env, stdout=f, stderr=subprocess.STDOUT, timeout=SECS[st]).returncode
            except subprocess.TimeoutExpired:
                rc = "timeout"
        text = open(log, encoding="utf-8", errors="replace").read()
        done = re.search(r"^SMOKE-%s: DONE.*$" % st.upper(), text, re.M)
        bad = bad_lines(log)
        if a.base_out:
            base = bad_lines(os.path.join(a.base_out, "smoke_%s.log" % st))
            bad = collections.Counter({k: v for k, v in bad.items() if k not in base})
        ok = rc == 0 and done is not None and not bad
        allok = allok and ok
        print("K2-SMOKE %-8s %s rc=%s %s; %d bad line kinds (%d lines)%s" % (st, "PASS" if ok else "FAIL", rc, done.group(0) if done else "no DONE line",
              len(bad), sum(bad.values()), " new vs base" if a.base_out else ""))
        for k, v in bad.most_common(10):
            print("    x%d %s" % (v, k))
    print("K2-SMOKE RESULT", "PASS" if allok else "FAIL")
    sys.exit(0 if allok else 1)


if __name__ == "__main__":
    main()
