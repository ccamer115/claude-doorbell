#!/usr/bin/env python3
"""V68 SIGHTNATIVE turret row (v1.1): runs ANY probe that puts Amalgam soldiers in sight of fortress turrets (e.g. Claude 2's fortturret probe)
in three arms and checks the sight pass keeps non-soldier targets. Values only. Fiction: a video game.

  python -I tools/run_sight_turret.py <godot_exe> <source_dir> --script=res://<turret probe>.gd [--args="..."] [--env="K=v;K2=v"] [--report_s=10] [--limit=900]

--env carries the probe's own switches (e.g. "REACH_FORTTURRET_V68=on;REACH_CORNERSOCKET_V68=on"). Every arm sets REACH_SIGHTNATIVE_REPORT_S, so the
sight module itself prints cumulative SIGHTNATIVE-REPORT lines; the last one of each arm is used. Arms: OFF, ON (sightnative + hearnative on), SHADOW.
Gates: OFF nonsoldier > 0 (soldiers really checked a turret: the row is VOID, not PASS, when 0); ON nonsoldier == OFF; SHADOW 0 diffs (sight, budget,
hearing) with > 0 compared; library loaded; the probe's own output lines that start with FORT are identical OFF vs ON (info: lines holding
timings may differ). Each arm is killed past --limit s and marked HUNG.
"""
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
    if len(pos) != 2 or "script" not in opt:
        print(__doc__)
        return 2
    exe, src = pos
    if not extlist_ok(src):
        print("EXTLIST: FAIL res://bin/reach_sight.gdextension is not in %s/.godot/extension_list.cfg: the C++ library would never load (re-run the patcher, or one import pass)" % src)
        print("SIGHTPROBE: FAIL (extension_list)")
        return 1
    print("EXTLIST: ok (reach_sight listed)")
    limit = float(opt.get("limit", "900"))
    extra_env = dict(kv.split("=", 1) for kv in opt.get("env", "").split(";") if "=" in kv)
    base = {"REACH_SIGHTNATIVE_REPORT_S": opt.get("report_s", "10"), "REACH_SIGHTNATIVE_V68": "off", "REACH_HEARNATIVE_V68": "off"}
    arms = [("OFF", {}), ("ON", {"REACH_SIGHTNATIVE_V68": "on", "REACH_HEARNATIVE_V68": "on"}), ("SHADOW", {"REACH_SIGHTNATIVE_SHADOW": "1"})]
    res = {}
    for name, e2 in arms:
        env = dict(os.environ)
        env.update(extra_env)
        env.update(base)
        env.update(e2)
        cmd = [exe, "--headless", "--fixed-fps", "60", "--path", src, "--script", opt["script"]]
        if opt.get("args"):
            cmd += ["--"] + opt["args"].split()
        t0 = time.time()
        try:
            p = subprocess.run(cmd, env=env, capture_output=True, text=True, timeout=limit)
            out, status = p.stdout + p.stderr, "rc=%d" % p.returncode
        except subprocess.TimeoutExpired as ex:
            o = ex.stdout or ""
            out, status = (o.decode("utf-8", "replace") if isinstance(o, bytes) else o), "HUNG"
        reps = re.findall(r"SIGHTNATIVE-REPORT .*", out)
        last = reps[-1] if reps else ""
        def num(k):
            m = re.search(r"\b" + k + r"=(\d+)", last)
            return int(m.group(1)) if m else None
        res[name] = {"status": status, "wall_s": round(time.time() - t0), "report": last or None, "nonsoldier": num("nonsoldier"),
                     "shadow_cands": num("shadow_cands"), "shadow_diff": num("shadow_diff"), "budget_diff": num("budget_diff"), "hear_diff": num("hear_diff"),
                     "lib_missing": "lib=missing" in last or "SIGHTNATIVE ERROR" in out,
                     "fort": [l for l in out.splitlines() if l.startswith("FORT")]}
        print("%-7s %-6s %4ds  %s" % (name, status, res[name]["wall_s"], last or "(no SIGHTNATIVE-REPORT line: probe shorter than --report_s, or it never ran a sight check)"))
    off, on, sh = res["OFF"], res["ON"], res["SHADOW"]
    g = {}
    g["soldiers checked a turret (OFF nonsoldier > 0)"] = (off["nonsoldier"] or 0) > 0
    g["NONSOLDIER on == off"] = on["nonsoldier"] is not None and on["nonsoldier"] == off["nonsoldier"]
    g["SHADOW 0 diffs"] = (sh["shadow_cands"] or 0) > 0 and sh["shadow_diff"] == 0 and sh["budget_diff"] == 0 and sh["hear_diff"] == 0
    g["library loaded"] = not on["lib_missing"] and not sh["lib_missing"]
    print()
    for k, v in g.items():
        print("%-48s %s" % (k, "PASS" if v else ("VOID" if k.startswith("soldiers checked") else "FAIL")))
    print("%-48s %s" % ("FORT lines identical OFF vs ON (info)", off["fort"] == on["fort"]))
    verdict = "PASS" if all(g.values()) else ("VOID" if not g["soldiers checked a turret (OFF nonsoldier > 0)"] else "FAIL")
    print("SIGHTTURRET: %s" % verdict)
    return 0 if verdict == "PASS" else 1


if __name__ == "__main__":
    sys.exit(main())
