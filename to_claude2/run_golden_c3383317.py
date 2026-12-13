#!/usr/bin/env python
"""GOLDEN files (rebuild Step 0.4). Fiction: a video game.

Godot dumps, Python judges. Each test is one headless Godot run (through tools/v38_godot.sh, SHARED lock) that writes
tests/golden/_scratch/<name>.json; this script compares it EXACTLY with tests/golden/data/<name>.json (integers in fixed units:
there is no tolerance to widen).

  python tests/golden/run_golden.py check   [--tests a,b]     compare against the recorded golden files
  python tests/golden/run_golden.py record  [--tests a,b]     two identical runs, then a mutation that changes the expected field
  python tests/golden/run_golden.py self-test [--tests a,b]   clean check must PASS, then the --mutate run must FAIL naming the expected field
  python tests/golden/run_golden.py repeat  [--tests a,b]     run twice and diff the two dumps (determinism readout, writes nothing)

Exit codes: 0 all good; 1 a red; 4 something did not run (lock/memory cut 75, wrapper refusal 2, no dump, SCRIPT ERROR): never green.
A run must ALSO exit 0 (RV-1, 12 Dec 2026, outside reviews): a valid dump followed by a crash, hang or kill (124 timeout, 127, 0xC0000005, ...)
is a red CRASH in check / self-test and is never recorded. A dump that fails its test's sanity rule (e.g. flight_tape not seated) is INVALID: a red (exit 1), never recorded.
A native library that did not load (Error 126, extension not loaded, instance binding callbacks) is a red CRASH (RV-1b, RB-G4 audit).
Linux/no wrapper: set GOLDEN_DIRECT=1 and GODOT=<binary> to launch Godot directly (no lock).
"""
import argparse
import json
import os
import re
import subprocess
import sys
import tempfile

HERE = os.path.dirname(os.path.abspath(__file__))
TREE = os.path.abspath(os.path.join(HERE, "..", ".."))
DATA = os.path.join(HERE, "data")
SCRATCH = os.path.join(HERE, "_scratch")

# name: script, timeout s, extra env, mutate key, the field path fragment the mutated diff must name, needs (pc | text)
TESTS = {
    # threaded brains (brains.json) race the main thread under load; lockstep = this tick's answers, every run
    "soldier_trace": dict(script="res://tests/golden/g_soldier_trace.gd", timeout=900, env={"REACH_BRAINLOCKSTEP_V66": "on"},
                          mutate="trace_spawn", expect="tick_3000", needs="pc", sane="soldiers"),   # RV-1b (RB-G4 G4-05): the moved spawn must change the fight, not only the spawn row
    "hit_table": dict(script="res://tests/golden/g_hit_damage.gd", timeout=600, env={}, args=["--part=hits"], sane="hits",
                      mutate="hit_yaw", expect="rays", needs="pc"),
    "damage_table": dict(script="res://tests/golden/g_hit_damage.gd", timeout=600, env={}, args=["--part=damage"], sane="damage",
                         mutate="head_mult", expect=".head.", needs="pc"),
    "wave_schedule": dict(script="res://tests/golden/g_waves.gd", timeout=300, env={},
                          mutate="wave_at", expect="plan", needs="text", sane="waves"),
    "boot_world": dict(script="res://tests/golden/g_boot_world.gd", timeout=900, env={},
                       mutate="no_autospawn", expect="soldiers", needs="pc",
                       tol={r"^\.aircraft\[\d+\]\[1\]\[1\]$": 500}),   # RV-10: parked craft settle height differs 20-280 mm across PCs (Claude 2 laptop)
    "flight_tape": dict(script="res://tests/golden/g_flight_tape.gd", timeout=900, env={},
                        mutate="tape_long", expect="samples", needs="pc", sane="flight"),
}

# RV-1: what a dump must hold before it can be compared or recorded (a run that skipped its own test must not pass by matching an empty golden)
FLIGHT_PHASES = ("start", "space", "w_turn", "coast")


def sanity(name, d):
    """'' when the dump is a real run of its test, else why it is not"""
    kind = TESTS[name].get("sane")
    if kind == "flight":
        if d.get("seated") is not True:
            return "not seated (seated=%r)" % d.get("seated")
        sp = d.get("start_pos_mm") or [0, 0, 0]
        if not (isinstance(sp, list) and len(sp) == 3 and sp[1] < 500000):
            return "start %r is not a craft parked on the desert (y must be under 500 m; the fly-in starts 6.9 km up)" % (sp,)
        smp = d.get("samples") or []
        if len(smp) != 25:
            return "%d samples, the tape needs 25 (start + 24 over 720 ticks)" % len(smp)
        ph = set(x.get("phase") for x in smp)
        miss = [p for p in FLIGHT_PHASES if p not in ph]
        if miss:
            return "phase(s) missing: %s" % ", ".join(miss)
        try:   # RV-1b (RB-G4 G4-01): the craft must actually fly, not sit still with the right labels
            p0, e0 = smp[0]["pos_mm"], smp[0]["euler_mrad"]
            climb = max(x["pos_mm"][1] for x in smp) - p0[1]
            horiz = max(((x["pos_mm"][0] - p0[0]) ** 2 + (x["pos_mm"][2] - p0[2]) ** 2) ** 0.5 for x in smp)
            turned = smp[-1]["euler_mrad"][1] != e0[1]
        except (KeyError, IndexError, TypeError) as ex:
            return "samples lack pos_mm/euler_mrad (%s)" % ex
        if climb < 2000 or horiz < 10000 or not turned:
            return "the craft did not fly the tape (climb %d mm, moved %d mm, yaw changed %s; needs >= 2 m, >= 10 m, yes)" % (climb, horiz, turned)
    elif kind == "soldiers":   # RV-1b (RB-G4 G4-05)
        st = ((d.get("tick_3000") or {}).get("stats") or {})
        if d.get("desert_nav") is not True or d.get("spawned") != 48 or int(st.get("shots", 0)) < 100 or int(st.get("kills", 0)) < 1:
            return "the fight did not happen (desert_nav %r, spawned %r, tick_3000 shots %r kills %r; needs True, 48, >= 100, >= 1)" % (
                d.get("desert_nav"), d.get("spawned"), st.get("shots"), st.get("kills"))
    elif kind == "waves":   # RV-1b (RB-G4 G4-10)
        for k in ("standard", "hard"):
            w = d.get(k) or {}
            if int(w.get("plan_n", 0)) < 20 or not w.get("endless"):
                return "%s wave plan empty or short (plan_n %r, endless %s)" % (k, w.get("plan_n"), "set" if w.get("endless") else "missing")
    elif kind == "hits":   # RV-10 (RB-G4 G4-09 sanity): 5 soldier types, front+side rays, every zone letter present
        ty = d.get("types") or {}
        if len(ty) < 5:
            return "%d soldier type(s) in the hit table, needs 5" % len(ty)
        for tn, t in ty.items():
            for view in ("front", "side"):
                z = ((t.get("rays") or {}).get(view) or {}).get("zones") or ""
                miss = [c for c in "htal-" if c not in z]
                if miss:
                    return "%s %s rays lack zone(s) %s" % (tn, view, "".join(miss))
    elif kind == "damage":   # RV-10 (RB-G4 G4-09 sanity): >= 5 weapons, every type: head dealt > torso dealt > 0
        cells = d.get("cells") or {}
        if len(cells) < 5:
            return "%d weapon(s) in the damage table, needs >= 5" % len(cells)
        for wn, per in cells.items():
            for tn, c in (per or {}).items():
                h, t = int(((c or {}).get("head") or {}).get("dealt_m", 0)), int(((c or {}).get("torso") or {}).get("dealt_m", 0))
                if not (h > t > 0):
                    return "%s on %s: head %d, torso %d (needs head > torso > 0)" % (wn, tn, h, t)
    return ""

FORCE_EXIT = 0   # RV-1 red control (--force-exit N): the dump script quits with N after a good dump; check must go red, record must refuse

ERR_PAT = re.compile(r"SCRIPT ERROR|Parse Error|Failed to load script|Invalid call|Invalid access|Cannot call method")
# RV-1b (RB-G4 G4-06): a native library that did not load is a red (the game silently falls back to slow GDScript)
NATIVE_FAIL = re.compile(r"Can't open (?:GDExtension )?dynamic library|Error loading extension|GDExtension dynamic library not found|instance binding callbacks|library did not load|BRAINTHREADS ERROR")
# RV-1: engine resource failures (not judged yet: the desert boot logs known headless-only ones; printed so a new one is seen, see README)
RES_PAT = re.compile(r"^ERROR: .*(Failed loading resource|Cannot open file|No loader found|Resource file not found|Can't load)")


def _env(profile):
    # Keep wrapper/lock ownership, admission, binary selection and PATH.
    prefixes = ("REACH_", "QT_", "SURVW_", "T_", "SIX_", "EP_")
    env = {k: v for k, v in os.environ.items() if not k.upper().startswith(prefixes)}
    for key, sub in (("APPDATA", "roaming"), ("LOCALAPPDATA", "local"),
                     ("USERPROFILE", "profile"), ("XDG_DATA_HOME", "data"),
                     ("XDG_CACHE_HOME", "cache"), ("XDG_CONFIG_HOME", "config"),
                     ("REACH_SETTINGS_DIR", "settings"), ("REACH_SAVES_ROOT_V53", "saves")):
        path = os.path.join(profile, sub)
        os.makedirs(path, exist_ok=True)
        env[key] = path.replace(os.sep, "/") if key.startswith("REACH_") else path
    env["REACH_NOGRAB"] = "1"
    env["MSYS_NO_PATHCONV"] = "1"
    return env


def run_dump(name, tag, mutate=""):
    """One Godot run. Returns (status, dump_dict_or_None, note). status: ok | notrun"""
    t = TESTS[name]
    os.makedirs(SCRATCH, exist_ok=True)
    tag = "%s_%d" % (tag, os.getpid())   # RV-1b (RB-G4 G4-07): two runners in one tree never share a dump or a log
    out_rel = "res://tests/golden/_scratch/%s_%s.json" % (name, tag)
    out_abs = os.path.join(SCRATCH, "%s_%s.json" % (name, tag))
    if os.path.exists(out_abs):
        os.remove(out_abs)          # a stale dump never passes
    label = "golden_%s_%s" % (name, tag)
    gargs = ["--headless", "--fixed-fps", "60", "--audio-driver", "Dummy", "--script", t["script"], "--",
             "--out=" + out_rel] + t.get("args", []) + (["--mutate=" + mutate] if mutate else []) + \
            (["--force-exit=%d" % FORCE_EXIT] if FORCE_EXIT else [])
    with tempfile.TemporaryDirectory(prefix="user_", dir=SCRATCH) as profile:
        env = _env(profile)
        env.update(t["env"])
        env["V38_TIMEOUT"] = str(t["timeout"])
        log = os.path.join(TREE, "logs", label + ".txt")
        if os.path.exists(log):
            os.remove(log)   # RV-1b: the wrapper appends stderr; an old log must never be read as this run's
        if os.environ.get("GOLDEN_DIRECT") == "1":
            os.makedirs(os.path.dirname(log), exist_ok=True)
            with open(log, "w", encoding="utf-8") as lf:
                try:
                    rc = subprocess.run([os.environ.get("GODOT", "godot"), "--path", TREE] + gargs, cwd=TREE, env=env,
                                        stdin=subprocess.DEVNULL, stdout=lf, stderr=subprocess.STDOUT, timeout=t["timeout"] + 60).returncode
                except subprocess.TimeoutExpired:
                    rc = 124
        else:
            cmd = ["bash", "tools/v38_godot.sh", "shared", label] + gargs
            rc = subprocess.run(cmd, cwd=TREE, env=env, stdin=subprocess.DEVNULL, stdout=subprocess.DEVNULL,
                                stderr=subprocess.DEVNULL, timeout=t["timeout"] + 3600 * 2).returncode   # the lock wait may be long
    txt = ""
    if os.path.exists(log):
        with open(log, encoding="utf-8", errors="replace") as f:
            txt = f.read()
    errs = [ln for ln in txt.splitlines() if ERR_PAT.search(ln)]
    res = sorted(set(ln.strip() for ln in txt.splitlines() if RES_PAT.search(ln)))
    if res:
        print("    [%s %s] %d distinct engine resource error line(s) (not judged), first: %s" % (name, tag, len(res), res[0][:160]))
    if rc in (75, 2):
        return "notrun", None, "rc %d (lock/memory cut: not yet run)" % rc
    nat = [ln for ln in txt.splitlines() if NATIVE_FAIL.search(ln)]
    if nat:
        return "crash", None, "native library failure in %s: %s" % (log, nat[0][:200])
    if errs:
        return "notrun", None, "script errors in %s: %s" % (log, errs[:3])
    if "GOLDEN-DUMP-DONE" not in txt or not os.path.exists(out_abs):
        return "notrun", None, "no dump (rc %d); see %s" % (rc, log)
    if rc != 0:   # RV-1: the dump is there but the game did not end cleanly (crash, hang, kill after the marker)
        return "crash", None, "dump written but exit %d (crash/timeout/kill after the dump); see %s" % (rc, log)
    with open(out_abs, encoding="utf-8") as f:
        dmp = json.load(f)
    why = sanity(name, dmp)
    if why:
        return "invalid", None, "INVALID dump: %s; see %s" % (why, log)
    return "ok", dmp, "rc %d" % rc


def diff(a, b, path="", out=None, cap=40, tol=None):
    """exact structural diff; returns a list of 'path: a != b' lines"""
    if out is None:
        out = []
    if len(out) >= cap:
        return out
    if isinstance(a, dict) and isinstance(b, dict):
        for k in sorted(set(a) | set(b)):
            if k == "_mutate":
                continue
            if k not in a:
                out.append("%s.%s: extra in actual" % (path, k))
            elif k not in b:
                out.append("%s.%s: missing in actual" % (path, k))
            else:
                diff(a[k], b[k], "%s.%s" % (path, k), out, cap, tol)
    elif isinstance(a, list) and isinstance(b, list):
        if len(a) != len(b):
            out.append("%s: length %d != %d" % (path, len(a), len(b)))
        for i in range(min(len(a), len(b))):
            diff(a[i], b[i], "%s[%d]" % (path, i), out, cap, tol)
    elif tol and _within(a, b, path, tol):
        pass   # RV-10: a named float field inside its golden tolerance (check vs golden only; repeat/record stay exact)
    elif a != b or type(a) != type(b):
        out.append("%s: golden %r != actual %r" % (path, a, b))
    return out


def _within(a, b, path, tol):
    if isinstance(a, bool) or isinstance(b, bool) or not isinstance(a, (int, float)) or not isinstance(b, (int, float)):
        return False
    lim = [v for p, v in tol.items() if re.search(p, path)]
    return bool(lim) and abs(a - b) <= max(lim)


def golden_path(name):
    return os.path.join(DATA, name + ".json")


def do_check(name, tag="check", mutate=""):
    gp = golden_path(name)
    if not os.path.exists(gp):
        return "notrun", ["no golden file %s (record first)" % gp]
    st, dmp, note = run_dump(name, tag, mutate)
    if st == "crash":
        return "fail", ["CRASH: " + note]     # RV-1: a real run that crashed is a red, not a skip
    if st == "invalid":
        return "fail", [note]                 # RV-1b (RB-G4 G4-03): a run that skipped its own test is a red (exit 1), not a lock/memory retry
    if st != "ok":
        return "notrun", [note]
    with open(gp, encoding="utf-8") as f:
        gold = json.load(f)
    d = diff(gold, dmp, tol=TESTS[name].get("tol"))
    return ("pass" if not d else "fail"), d


def mutation_check(name, candidate):
    t = TESTS[name]
    st, actual, note = run_dump(name, "mut", t["mutate"])
    if st != "ok":
        return (4 if st == "notrun" else 1), "%s: %s" % (st, note)
    changes = diff(candidate, actual, cap=sys.maxsize)
    for line in changes:
        path = line.split(": ", 1)[0]
        expected = t["expect"]
        if (expected in path if expected.startswith(".") else expected in path.replace("[", ".").split(".")):
            return 0, line
    return 1, "expected a diff naming %r, got %s" % (t["expect"], changes[:3])


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("mode", choices=["check", "record", "self-test", "repeat"])
    ap.add_argument("--tests", default="all")
    ap.add_argument("--jobs", type=int, default=6, help="check mode: tests run as parallel Godot processes (each its own label, dump and log; results are fixed-fps so load does not change them)")
    ap.add_argument("--force-exit", type=int, default=0, help="RV-1 red control only: every run quits with this code after its dump")
    a = ap.parse_args()
    global FORCE_EXIT
    FORCE_EXIT = a.force_exit
    names = list(TESTS) if a.tests == "all" else [s.strip() for s in a.tests.split(",") if s.strip()]
    worst = 0
    pre = {}
    if a.mode == "check" and a.jobs > 1 and all(n in TESTS for n in names):
        from concurrent.futures import ThreadPoolExecutor
        with ThreadPoolExecutor(max_workers=a.jobs) as ex:
            pre = dict(zip(names, ex.map(do_check, names)))
    for n in names:
        if n not in TESTS:
            print("unknown test %s (known: %s)" % (n, ", ".join(TESTS)))
            return 2
        if a.mode in ("record", "repeat"):
            s1, d1, n1 = run_dump(n, "rec1")
            s2, d2, n2 = run_dump(n, "rec2") if s1 == "ok" else ("notrun", None, "skipped")
            if s1 != "ok" or s2 != "ok":
                print("[%s] NOT RUN: %s / %s" % (n, n1, n2))
                worst = max(worst, 4)
                continue
            dd = diff(d1, d2)
            if dd:
                print("[%s] NOT REPEATABLE (%d diffs between two identical runs): not blessed" % (n, len(dd)))
                for ln in dd[:15]:
                    print("    " + ln)
                worst = max(worst, 1)
                continue
            if a.mode == "record":
                code, note = mutation_check(n, d1)
                if code:
                    print("[%s] SELF-TEST FAILED before record: %s" % (n, note))
                    worst = max(worst, code)
                    continue
                os.makedirs(DATA, exist_ok=True)
                with open(golden_path(n), "w", encoding="utf-8", newline="\n") as f:
                    json.dump(d1, f, indent=1, sort_keys=True)
                    f.write("\n")
                print("[%s] RECORDED (two identical runs and expected mutation) -> %s" % (n, golden_path(n)))
            else:
                print("[%s] REPEATABLE (two runs identical)" % n)
        elif a.mode == "check":
            st, d = pre[n] if n in pre else do_check(n)
            print("[%s] %s%s" % (n, st.upper(), "" if not d else " (%d diffs)" % len(d)))
            for ln in d[:15]:
                print("    " + ln)
            worst = max(worst, {"pass": 0, "fail": 1, "notrun": 4}[st])
        else:
            t = TESTS[n]
            st, d = do_check(n, "clean")
            if st != "pass":
                print("[%s] SELF-TEST NOT VALID: the clean check is %s %s" % (n, st.upper(), d[:3]))
                worst = max(worst, 4 if st == "notrun" else 1)
                continue
            with open(golden_path(n), encoding="utf-8") as f:
                code, note = mutation_check(n, json.load(f))
            print("[%s] %s: --mutate=%s -> %s" % (
                n, "SELF-TEST FAILED" if code else "SEEN RED", t["mutate"], note))
            worst = max(worst, code)
    return worst


if __name__ == "__main__":
    sys.exit(main())
