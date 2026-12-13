#!/usr/bin/env python3
"""CC2 selftest: for each planted switch, drive bisect.py round by round, answering from a real Godot run of the cut tree (allprobe.gd: every
switch's real reader under the round's env). PASS = every bisect names the planted switch in <= 6 halving rounds. Fiction: a video game.
usage: selftest.py <tree> <godot> [--only a,b] [--jobs 4] [--red]   (--red: answer the opposite every round: must FAIL)"""
import json, os, shutil, subprocess, sys, tempfile, concurrent.futures as cf
HERE = os.path.dirname(os.path.abspath(__file__))
KIT = os.path.dirname(HERE)
tree, godot = sys.argv[1], sys.argv[2]
a = sys.argv[3:]
red = "--red" in a
jobs = int(a[a.index("--jobs") + 1]) if "--jobs" in a else 4
names = [l.split("\t")[0] for l in open(os.path.join(KIT, "switches.tsv")) if l.strip() and not l.startswith("#")]
if "--only" in a:
    names = a[a.index("--only") + 1].split(",")
os.makedirs(os.path.join(tree, "tests", "_cc2"), exist_ok=True)
shutil.copy(os.path.join(HERE, "allprobe.gd"), os.path.join(tree, "tests", "_cc2", "allprobe.gd"))
base_env = {k: v for k, v in os.environ.items() if not k.startswith("REACH_")}


def bug(plant, envfile):
    e = dict(base_env)
    for kv in open(envfile).read().split():
        k, v = kv.split("=", 1)
        e[k] = v
    e["CC2_PLANT"] = plant
    r = subprocess.run([godot, "--headless", "--path", tree, "-s", "res://tests/_cc2/allprobe.gd"], capture_output=True, text=True, env=e, timeout=300)
    return "CC2 BUG" in r.stdout


def run(plant):
    d = tempfile.mkdtemp()
    env = dict(os.environ, BISECT_STATE=os.path.join(d, "s.json"), BISECT_OUT=d)
    py = lambda *x: subprocess.run([sys.executable, "-I", os.path.join(KIT, "bisect.py")] + list(x), capture_output=True, text=True, env=env).stdout
    log = [py("start")]
    halving = 0
    for _ in range(12):
        s = json.load(open(os.path.join(d, "s.json")))
        if s.get("done"):
            break
        b = bug(plant, os.path.join(d, "BISECT_ROUND.env"))
        if red:
            b = not b if s["round"] > 0 else b
        if s["round"] > 0:
            halving += 1
        log.append(py("still" if b else "gone"))
    s = json.load(open(os.path.join(d, "s.json")))
    shutil.rmtree(d)
    ok = s.get("done") == plant and halving <= 6
    return plant, s.get("done"), halving, ok


res = list(cf.ThreadPoolExecutor(jobs).map(run, names))
bad = 0
for plant, found, h, ok in res:
    bad += 0 if ok else 1
    print("CC2SELF %-22s found %-24s halving rounds %d (+1 proof) %s" % (plant, found, h, "ok" if ok else "BAD"))
mx = max(h for _, _, h, _ in res)
print("CC2SELF %s: %d planted, %d found right, worst %d halving rounds (+1 proof round)%s" % ("PASS" if bad == 0 else "FAIL", len(res), len(res) - bad, mx, " [red: answers inverted]" if red else ""))
sys.exit(0 if bad == 0 else 1)
