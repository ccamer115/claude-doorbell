#!/usr/bin/env python3
"""SPREADPAIRS (spreadpairs_v68) PC probe. Apply first: python -I tools/patch_spreadpairs_v68.py <scratch source> --check, then --apply.
Fiction: a video game.

  FUNCTIONAL (values only, SHARED is fine):
    python -I tools/run_spreadpairs_probe.py <godot_exe> <scratch_source> --bat=<V68 PLAY.bat> [--n=200] [--secs=90] [--close=200] [--limit=1500]
                                             [--out=spreadpairs_func_2026-12-09.json]
  TIMING (EXCLUSIVE hold only):
    ... --timing [--ns=100,200] [--secs=120] --out=spreadpairs_timing_2026-12-09.json

Functional arms (tests/v68spreadpairs/sp_probe.gd = the desert skirmish with CFGFAST, --track jsonl -> sha256 digest), each killed past --limit (HUNG):
  OFF / OFF2      switch off, twice            -> DET (else the digest gates are VOID)
  ON              REACH_SPREADPAIRS_V68=on     -> digest == OFF; SPREADPAIRS-USED
  SHADOW          REACH_SPREADPAIRS_SHADOW=1   -> SPREADPAIRS-SAME PASS (and the per-check cost, loop vs C++)
  RED-SHADOW      SHADOW + CONTROL=skew        -> SPREADPAIRS-SAME must FAIL
  RED-ON          ON + CONTROL=skew            -> digest must DIFFER from OFF
  NODLL           ON, reach_ai's .gdextension hidden -> runs, loud error line, digest == OFF
  UNIT / UNIT-RED tests/v68spreadpairs/unit_pairs.gd (Windows DLL): PAIRS-LOAD/SAME/GATHER PASS; with skew PAIRS-SAME FAIL
Timing arms per n: OFF, ON, OFF-END (drift within 5 %, else CONTENDED, redo).
"""
import hashlib
import json
import os
import re
import subprocess
import sys
import time

KEYS = ["DESKIRMISH done", "DESKIRMISH perf", "DESWALK-PROGRESS", "SPREADPAIRS-USED", "SPREADPAIRS-SAME", "CPPNOV-ALIVE", "CPPNOV-CFGFAST",
        "PAIRS-LOAD", "PAIRS-SAME", "PAIRS-GATHER", "WATCHDOG"]
CLEAR = ("REACH_SPREADPAIRS_V68", "REACH_SPREADPAIRS_SHADOW", "REACH_SPREADPAIRS_CONTROL")


def bat_switches(path):
    out = {}
    txt = open(path, encoding="utf-8", errors="replace").read()
    for m in re.finditer(r'set\s+"?(REACH_[A-Z0-9_]+)=([^"\r\n]*)"?', txt, re.I):
        out[m.group(1).upper()] = m.group(2).strip()
    for k in ("REACH_NET_V67", "REACH_NET_NAME_V67"):
        out.pop(k, None)
    return out


def sha(path):
    if not os.path.isfile(path):
        return None
    return hashlib.sha256(open(path, "rb").read()).hexdigest()[:16]


def run(exe, src, script, args, extra, base, limit):
    env = dict(os.environ)
    env.update(base)
    for k in CLEAR:
        env.pop(k, None)
    env["REACH_CPPNOV_CFGFAST"] = "1"
    env.update(extra)
    cmd = [exe, "--headless", "--fixed-fps", "60", "--path", src, "--script", script, "--"] + list(args)
    t0 = time.time()
    try:
        p = subprocess.run(cmd, env=env, capture_output=True, text=True, timeout=limit, encoding="utf-8", errors="replace")
        out, status = p.stdout + p.stderr, "rc=%d" % p.returncode
    except subprocess.TimeoutExpired as e:
        raw = e.stdout or b""
        out, status = (raw.decode("utf-8", "replace") if isinstance(raw, bytes) else raw), "HUNG"
    r = {"status": status, "wall_s": round(time.time() - t0)}
    for key in KEYS:
        m = re.search(re.escape(key) + r".*", out)
        r[key] = m.group(0)[:400] if m else None
    r["errors"] = len(re.findall(r"SCRIPT ERROR", out))
    r["loud_fallback"] = "SPREADPAIRS ERROR" in out or "reach_ai.gdextension" in out
    return r


def main():
    pos = [a for a in sys.argv[1:] if not a.startswith("--")]
    opt = dict((a[2:].split("=", 1) + [""])[:2] for a in sys.argv[1:] if a.startswith("--"))
    if len(pos) != 2 or not opt.get("bat"):
        print(__doc__)
        return 2
    exe, src = pos
    base = bat_switches(opt["bat"])
    limit = float(opt.get("limit", "1500"))
    fight = "res://tests/v68spreadpairs/sp_probe.gd"
    el = os.path.join(src, ".godot", "extension_list.cfg")
    listed = os.path.isfile(el) and "res://bin/reach_ai.gdextension" in open(el, encoding="utf-8").read()
    if not listed:
        print("SPREADPAIRS SETUP FAIL: .godot/extension_list.cfg does not list res://bin/reach_ai.gdextension, so Godot never loads it.")
        print("  Fix: re-run tools/patch_spreadpairs_v68.py <tree> --apply (adds the line), or <godot> --headless --import --path <tree>.")
        return 3
    res = {}
    if "timing" in opt:
        for n in opt.get("ns", "100,200").split(","):
            for name, extra in (("OFF", {}), ("ON", {"REACH_SPREADPAIRS_V68": "on"}), ("OFF-END", {})):
                r = run(exe, src, fight, ["--n=" + n, "--secs=" + opt.get("secs", "120"), "--seed=1", "--close=" + opt.get("close", "200"), "--perf"], extra, base, limit)
                m = re.search(r"frame mean ([\d.]+) ms, p95 ([\d.]+) ms, worst ([\d.]+)", r["DESKIRMISH perf"] or "")
                r["mean_ms"], r["p95_ms"], r["worst_ms"] = (float(m.group(1)), float(m.group(2)), float(m.group(3))) if m else (None, None, None)
                res["n%s-%s" % (n, name)] = r
                print("n=%-4s %-8s %-6s mean=%s p95=%s worst=%s" % (n, name, r["status"], r["mean_ms"], r["p95_ms"], r["worst_ms"]))
                sys.stdout.flush()
            a, b = res["n%s-OFF" % n]["mean_ms"], res["n%s-OFF-END" % n]["mean_ms"]
            res["n%s-DRIFT" % n] = {"ok": bool(a and b and abs(b - a) / a <= 0.05)}
        verdict = "TIMING DONE" + ("" if all(v["ok"] for k, v in res.items() if k.endswith("DRIFT")) else " (CONTENDED: redo)")
        out = {"mode": "timing", "arms": res, "verdict": verdict}
    else:
        fa = ["--n=" + opt.get("n", "200"), "--secs=" + opt.get("secs", "90"), "--seed=1", "--close=" + opt.get("close", "200")]
        arms = [("OFF", fight, {}), ("OFF2", fight, {}), ("ON", fight, {"REACH_SPREADPAIRS_V68": "on"}),
                ("SHADOW", fight, {"REACH_SPREADPAIRS_SHADOW": "1"}),
                ("RED-SHADOW", fight, {"REACH_SPREADPAIRS_SHADOW": "1", "REACH_SPREADPAIRS_CONTROL": "skew"}),
                ("RED-ON", fight, {"REACH_SPREADPAIRS_V68": "on", "REACH_SPREADPAIRS_CONTROL": "skew"}),
                ("NODLL", fight, {"REACH_SPREADPAIRS_V68": "on"}),
                ("UNIT", "res://tests/v68spreadpairs/unit_pairs.gd", {}),
                ("UNIT-RED", "res://tests/v68spreadpairs/unit_pairs.gd", {"REACH_SPREADPAIRS_CONTROL": "skew"})]
        os.makedirs(os.path.join(src, "logs", "v68spreadpairs"), exist_ok=True)
        for name, script, extra in arms:
            args = (fa + ["--track=res://logs/v68spreadpairs/%s.jsonl" % name]) if script == fight else []
            hidden = []
            try:
                if name == "NODLL":
                    p = os.path.join(src, "bin", "reach_ai.gdextension")
                    if os.path.isfile(p):
                        os.rename(p, p + ".sp_hidden")
                        hidden.append(p)
                r = run(exe, src, script, args, extra, base, limit)
            finally:
                for p in hidden:
                    os.rename(p + ".sp_hidden", p)
            r["digest"] = sha(os.path.join(src, "logs", "v68spreadpairs", name + ".jsonl")) if args else None
            res[name] = r
            print("%-10s %-6s %5ds digest=%s errors=%d  %s" % (name, r["status"], r["wall_s"], r["digest"], r["errors"],
                  r["SPREADPAIRS-SAME"] or r["SPREADPAIRS-USED"] or r["PAIRS-SAME"] or ""))
            sys.stdout.flush()
        dg = lambda k: res[k]["digest"]
        det = dg("OFF") is not None and dg("OFF") == dg("OFF2")
        g = {
            "DET: OFF == OFF2": det,
            "SAME: ON digest == OFF": dg("ON") is not None and dg("ON") == dg("OFF"),
            "USED: ON took its pairs from C++": "PASS" in (res["ON"]["SPREADPAIRS-USED"] or ""),
            "SAME: SHADOW 0 differ": "PASS" in (res["SHADOW"]["SPREADPAIRS-SAME"] or ""),
            "RED: RED-SHADOW differs": "FAIL" in (res["RED-SHADOW"]["SPREADPAIRS-SAME"] or ""),
            "RED: RED-ON digest differs from OFF": dg("RED-ON") is not None and dg("RED-ON") != dg("OFF"),
            "FALLBACK: no DLL -> runs + loud": res["NODLL"]["DESKIRMISH done"] is not None and res["NODLL"]["loud_fallback"],
            "FALLBACK: no DLL -> same fight as OFF": dg("NODLL") is not None and dg("NODLL") == dg("OFF"),
            "ON: no new script errors vs OFF": res["ON"]["errors"] <= res["OFF"]["errors"],
            "UNIT: PAIRS-LOAD/SAME/GATHER pass": all("PASS" in (res["UNIT"][k] or "") for k in ("PAIRS-LOAD", "PAIRS-SAME", "PAIRS-GATHER")),
            "RED: UNIT-RED PAIRS-SAME fails": "FAIL" in (res["UNIT-RED"]["PAIRS-SAME"] or ""),
        }
        for k, v in g.items():
            void = (not det) and ("digest" in k or "same fight" in k)
            print("  %-48s %s" % (k, "VOID" if void else ("PASS" if v else "FAIL")))
        verdict = "SPREADPAIRS PASS" if all(g.values()) else "SPREADPAIRS FAIL"
        out = {"mode": "functional", "arms": res, "gates": g, "verdict": verdict}
    print("SPREADPAIRS verdict: " + out["verdict"])
    if opt.get("out"):
        json.dump(out, open(opt["out"], "w", encoding="utf-8"), indent=1)
        print("written " + opt["out"])
    return 0


if __name__ == "__main__":
    sys.exit(main())
