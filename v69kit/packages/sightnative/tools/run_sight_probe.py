#!/usr/bin/env python3
"""V68 SIGHTNATIVE probe runner (values only, no timing; fine on a busy PC). Fiction: a video game.

  python -I tools/run_sight_probe.py <godot_exe> <source_dir> [--n=200] [--secs=60] [--seed=1] [--close=60] [--limit=900] [--out=<json>]

Runs tests/v68sight/sight_same.gd (the 200-soldier desert skirmish) in these arms, each killed past --limit seconds and marked HUNG (WATCHDOG rule):
  OFF      both switches off, counting on                     -> the BEFORE cost
  OFF2     the same again                                     -> determinism control (its digest must equal OFF, else the digest gate is VOID)
  ON       sightnative_v68 + hearnative_v68 on, counting on   -> the AFTER cost; digest must equal OFF (same fight, same answers)
  SHADOW   C++ beside GDScript, every answer compared         -> SIGHTNATIVE-SAME must PASS
  RED-CONE SHADOW with REACH_SIGHTNATIVE_CONTROL=cone         -> SIGHTNATIVE-SAME must FAIL
  RED-CONEON ON with REACH_SIGHTNATIVE_CONTROL=cone           -> digest must DIFFER from OFF (v1.1: the gameplay red through the live native path)
  RED-HEAD  ON with REACH_SIGHTNATIVE_CONTROL=nohead          -> optional (--arms=...,RED-HEAD): bites only where low cover blocks a chest ray but not
            the head ray. The 9 Dec desert probe had none (RED-HEAD digest incl. los_rays == OFF), so it is not a gate.
  --arms=OFF,RED-CONEON  runs only those arms (gates whose arms did not run are skipped).
  RED-HEAR SHADOW with REACH_SIGHTNATIVE_CONTROL=hear_half    -> SIGHTNATIVE-SAME must FAIL (hearing drops)
Turret row: SIGHTNATIVE-NONSOLDIER must be equal in OFF and ON (and > 0 once a build has fortress turrets in reach of soldiers).
"""
import json
import os
import re
import subprocess
import sys
import time

def extlist_ok(src):
    """A new .gdextension loads only if listed in .godot/extension_list.cfg; else Godot silently runs the GDScript fallback (SPREADPAIRS, 9 Dec)."""
    f = os.path.join(src, ".godot", "extension_list.cfg")
    try:
        return "res://bin/reach_sight.gdextension" in open(f, encoding="utf-8").read()
    except OSError:
        return False


def main():
    pos = [a for a in sys.argv[1:] if not a.startswith("--")]
    opt = dict(a[2:].split("=", 1) for a in sys.argv[1:] if a.startswith("--") and "=" in a)
    if len(pos) != 2:
        print(__doc__)
        return 2
    exe, src = pos
    if not extlist_ok(src):
        print("EXTLIST: FAIL res://bin/reach_sight.gdextension is not in %s/.godot/extension_list.cfg: the C++ library would never load (re-run the patcher, or one import pass)" % src)
        print("SIGHTPROBE: FAIL (extension_list)")
        return 1
    print("EXTLIST: ok (reach_sight listed)")
    n, secs, seed, close = opt.get("n", "200"), opt.get("secs", "60"), opt.get("seed", "1"), opt.get("close", "60")
    limit = float(opt.get("limit", "900"))
    base = {"REACH_SIGHTNATIVE_COUNT": "1", "REACH_SIGHTNATIVE_V68": "off", "REACH_HEARNATIVE_V68": "off"}
    arms = [
        ("OFF", {}),
        ("OFF2", {}),
        ("ON", {"REACH_SIGHTNATIVE_V68": "on", "REACH_HEARNATIVE_V68": "on"}),
        ("SHADOW", {"REACH_SIGHTNATIVE_SHADOW": "1"}),
        ("RED-CONE", {"REACH_SIGHTNATIVE_SHADOW": "1", "REACH_SIGHTNATIVE_CONTROL": "cone"}),
        ("RED-CONEON", {"REACH_SIGHTNATIVE_V68": "on", "REACH_HEARNATIVE_V68": "on", "REACH_SIGHTNATIVE_CONTROL": "cone"}),
        ("RED-HEAD", {"REACH_SIGHTNATIVE_V68": "on", "REACH_HEARNATIVE_V68": "on", "REACH_SIGHTNATIVE_CONTROL": "nohead"}),
        ("RED-HEAR", {"REACH_SIGHTNATIVE_SHADOW": "1", "REACH_SIGHTNATIVE_CONTROL": "hear_half"}),
    ]
    import os
    want = opt.get("arms", "OFF,OFF2,ON,SHADOW,RED-CONE,RED-CONEON,RED-HEAR").split(",")
    arms = [a for a in arms if a[0] in want]
    res = {}
    for name, extra in arms:
        env = dict(os.environ)
        env.update(base)
        env.update(extra)
        cmd = [exe, "--headless", "--fixed-fps", "60", "--path", src, "--script", "res://tests/v68sight/sight_same.gd", "--",
               "--n=" + n, "--secs=" + secs, "--seed=" + seed, "--close=" + close]
        t0 = time.time()
        try:
            p = subprocess.run(cmd, env=env, capture_output=True, text=True, timeout=limit)
            out, status = p.stdout + p.stderr, "rc=%d" % p.returncode
        except subprocess.TimeoutExpired as e:
            out, status = ((e.stdout or b"").decode("utf-8", "replace") if isinstance(e.stdout, bytes) else (e.stdout or "")), "HUNG"
        r = {"status": status, "wall_s": round(time.time() - t0)}
        for key in ["SIGHTNATIVE-COST", "SIGHTNATIVE-SAME", "SIGHTNATIVE-NONSOLDIER", "SIGHTNATIVE-DIGEST", "SIGHTNATIVE ERROR", "DESKIRMISH done"]:
            m = re.search(re.escape(key) + r".*", out)
            r[key] = m.group(0) if m else None
        d = re.search(r"SIGHTNATIVE-DIGEST (\w+)", out)
        r["digest"] = d.group(1) if d else None
        ns = re.search(r"gd_can_see_on_nonsoldiers=(\d+)", out)
        r["nonsoldier"] = int(ns.group(1)) if ns else None
        res[name] = r
        print("%-9s %-6s %4ds  digest=%s  %s" % (name, status, r["wall_s"], r["digest"], r["SIGHTNATIVE-SAME"] or ""))
    def has(*names):
        return all(nm in res for nm in names)
    g = {}
    if has("OFF", "OFF2"):
        g["determinism (OFF == OFF2)"] = res["OFF"]["digest"] is not None and res["OFF"]["digest"] == res["OFF2"]["digest"]
    if has("OFF", "ON"):
        g["SAME: ON digest == OFF"] = res["ON"]["digest"] is not None and res["ON"]["digest"] == res["OFF"]["digest"]
        g["NONSOLDIER on == off"] = res["ON"]["nonsoldier"] is not None and res["ON"]["nonsoldier"] == res["OFF"]["nonsoldier"]
    if has("SHADOW"):
        g["SAME: shadow 0 diffs"] = bool(res["SHADOW"]["SIGHTNATIVE-SAME"] and "PASS" in res["SHADOW"]["SIGHTNATIVE-SAME"])
    if has("RED-CONE"):
        g["RED cone (shadow) fails"] = bool(res["RED-CONE"]["SIGHTNATIVE-SAME"] and "FAIL" in res["RED-CONE"]["SIGHTNATIVE-SAME"])
    if has("OFF", "RED-CONEON"):
        g["RED cone (live) digest differs"] = res["RED-CONEON"]["digest"] is not None and res["RED-CONEON"]["digest"] != res["OFF"]["digest"]
    if has("RED-HEAR"):
        g["RED hear_half fails"] = bool(res["RED-HEAR"]["SIGHTNATIVE-SAME"] and "FAIL" in res["RED-HEAR"]["SIGHTNATIVE-SAME"])
    g["library loaded (no SIGHTNATIVE ERROR)"] = all(res[a]["SIGHTNATIVE ERROR"] is None for a in res)
    info = {}
    if has("OFF", "RED-HEAD"):
        info["RED-HEAD digest differs (info only: needs low cover)"] = res["RED-HEAD"]["digest"] != res["OFF"]["digest"]
    print()
    for k, v in g.items():
        print("%-40s %s" % (k, "PASS" if v else ("VOID" if k.startswith("SAME: ON") and not g.get("determinism (OFF == OFF2)", True) else "FAIL")))
    for k, v in info.items():
        print("%-40s %s" % (k, v))
    if "OFF" in res:
        print("\nBEFORE (OFF): " + str(res["OFF"]["SIGHTNATIVE-COST"]))
    if "ON" in res:
        print("AFTER  (ON):  " + str(res["ON"]["SIGHTNATIVE-COST"]))
    verdict = "PASS" if all(g.values()) else "FAIL"
    print("SIGHTPROBE: %s" % verdict)
    if "out" in opt:
        with open(opt["out"], "w", encoding="utf-8") as f:
            json.dump({"arms": res, "gates": g, "info": info, "verdict": verdict}, f, indent=1)
    return 0 if verdict == "PASS" else 1

if __name__ == "__main__":
    sys.exit(main())
