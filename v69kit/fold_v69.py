#!/usr/bin/env python3
# V69 fold driver (thread "Prepare the V69 build", 11 Dec 2026). Fiction: a video game.
# Usage:  python -I fold_v69.py <fold3 source dir> [--dry]      (run from anywhere; packages are beside this file)
# Applies every V69 package in order: copy files/, patcher --check, then apply. Already-applied = OK (idempotent patchers).
# Never stops on a failure: logs it, keeps going, prints a summary. Log: <this dir>/fold_log/. Cloud dry run on fold2: 39/39 clean.
import os, sys, subprocess, shutil, hashlib, json, time
HERE = os.path.dirname(os.path.abspath(__file__)); K = os.path.join(HERE, "packages")
S = os.path.abspath(sys.argv[1]); DRY = "--dry" in sys.argv
OUT = os.path.join(HERE, "fold_log"); os.makedirs(OUT, exist_ok=True)
PY = [sys.executable, "-I"]
ALREADY = ("already", "nothing to do", "SKIP (already", "SAME", "present")
def h8(p): return hashlib.sha256(open(p, "rb").read()).hexdigest()[:8] if os.path.exists(p) else "MISSING"
def run(cmd, log, timeout=1800):
    try: r = subprocess.run(cmd, cwd=S, capture_output=True, text=True, timeout=timeout); o = r.stdout + r.stderr; rc = r.returncode
    except subprocess.TimeoutExpired: o, rc = "HUNG (watchdog)", 124
    open(log, "a", encoding="utf-8").write("$ " + " ".join(cmd) + "\n" + o + f"\n[rc={rc}]\n"); return rc, o
def copy(src):
    if os.path.isdir(src) and not DRY: shutil.copytree(src, S, dirs_exist_ok=True)
def tail(t, n=3): return " | ".join([l for l in t.strip().splitlines() if l.strip()][-n:])[:400]
# (label, package dir, dirs to copy first, patcher, apply args, check args)
STEPS = [
 ("C1 beetleslow", "beetleslow-v68", ["files"], "tools/patch_beetleslow_v68.py", [], ["--check"]),
 ("C2 reqinside", "reqinside-v68", ["files"], "tools/patch_reqinside_v68.py", [], ["--check"]),
 ("C3 nosefwd", "nosefwd_v68", ["source"], "source/tools/patch_nosefwd_v68.py", [], ["--check"]),
 ("C4 firesnd", "firesnd_v68", ["files"], "tools/patch_firesnd_v68.py", ["--apply"], ["--check"]),
 ("C5 farshell", "farshell_v68", ["files"], "tools/patch_farshell_v68.py", ["--apply"], ["--check"]),
 ("C6 bulltrack v4", "bulltrack-v68", ["files"], "tools/patch_bulltrack_v68.py", [], ["--check"]),
 ("C7 ridgefix v1.4.2", "ridgefix-v68", [], "apply_ridgefix_v68.py", [], ["--check"]),
 ("C8 flyin v1.2", "flyin-v69", ["files"], "tools/patch_flyin_v69.py", [], ["--check"]),
 ("1 UNSTICKEXC", "edges", ["tree"], "UNSTICK", None, None),
 ("2 FFXGAPS FIX1", "ffxgaps-v68", [], "tools/patch_ffxgaps_v68.py", [], ["--check"]),
 ("5a PC_BATCH 08+08c", "pcbatch08", None, "PCBATCH", None, None),
 ("5b MOTH_V68d", "moth68d", None, "MOTH68D", None, None),
 ("5b' hovertrim", "MOTH_V68", ["files"], "tools/patch_hovertrim_v68.py", [], ["--check"]),
 ("5c spreadpairs v1.1", "spreadpairs-v68", ["files"], "tools/patch_spreadpairs_v68.py", ["--apply"], ["--check"]),
 ("5d hexgrid", "hexgrid-v69", ["files"], "tools/patch_hexgrid_v69.py", [], ["--check"]),
 ("6 stallflight v1.4h", "stallflight-v69", ["files"], "tools/patch_stallflight_v69.py", [], ["--check"]),
 ("7 rolltakeoff v1.7", "rolltakeoff-v69", ["files"], "tools/patch_rolltakeoff_v69.py", [], ["--check"]),
 ("7b boost v1.1", "boost-v69", ["files"], "tools/patch_boost_v69.py", [], ["--check"]),
 ("A1 baserespawn", "baserespawn-v68", [], "tools/patch_baserespawn_v68.py", [], ["--check"]),
 ("A2 airbal", "airbal-v68", [], "tools/patch_airbal_v68.py", [], ["--check"]),
 ("A3 tiltsafe v1.3", "tiltsafe-v68", ["files"], "tools/patch_tiltsafe_v68.py", [], ["--check"]),
 ("A4 elevup", "elevup-v68", ["files"], "tools/patch_elevup_v68.py", [], ["--check"]),
 ("A5 crewfix", "crewfix-v68", ["files"], "tools/patch_crewfix_v68.py", [], ["--check"]),
 ("A6 groundsweep v1.4", "groundsweep-v68", ["files"], "tools/patch_groundsweep_v68.py", [], ["--check"]),
 ("A7 beetlefix", "beetlefix-v68", ["files"], "tools/patch_beetlefix_v68.py", [], ["--check"]),
 ("A8 bayexit", "bayexit-v69", ["files"], "tools/patch_bayexit_v69.py", [], ["--check"]),
 ("A9 firetime", "firetime_v68", ["files"], "tools/patch_firetime_v68.py", ["--apply"], ["--check"]),
 ("A10 vehsmoke v7.3 01c03a6", "vehsmoke-v68", ["files"], "tools/patch_vehsmoke_v68.py", [], ["--check"]),
 ("A10b wreckrest", "wreckrest-v68", ["files"], "tools/patch_wreckrest_v68.py", [], ["--check"]),
 ("A11 blastwall", "blastwall-v68", ["files"], "tools/patch_blastwall_v68.py", [], ["--check"]),
 ("A12 mothp3", "moth", ["files"], "tools/patch_mothp3_v69.py", [], ["--check"]),
 ("A13 hoverweight", "hoverweight-v69", ["files"], "tools/patch_hoverweight_v69.py", [], ["--check"]),
 ("A14 dbslide", "dbslide-v68", ["files"], "tools/patch_dbslide_v68.py", [], ["--check"]),
 ("A15 tacmapreal", "tacmapreal-v69", ["files"], "tools/patch_tacmapreal_v69.py", [], ["--check"]),
 ("A16 tankfollow", "tankfollow-v68", ["tree"], "tools/patch_tankfollow_v68.py", ["--apply"], ["--check"]),
 ("A17 strike", "strike-v69", ["files"], "tools/patch_strike_v69.py", [], ["--check"]),
 ("A18 labelfix", "labelfix", ["files"], "tools/patch_labelfix_v68.py", [], ["--check"]),
 ("A19 sightnative+hearnative v1.1", "sightnative", [], "tools/patch_sightnative_v68.py", [], ["--check"]),
]
res = []
for label, pk, copies, pat, aargs, cargs in STEPS:
    d = os.path.join(K, pk); log = os.path.join(OUT, label.split()[0] + ".log"); open(log, "w").close()
    r = {"label": label, "status": "?"}
    try:
        if pat == "UNSTICK":
            b = h8(os.path.join(S, "fps/v61/veh/unstick.gd"))
            if b == "cef3b6ae": r.update(status="OK (already)", note=b)
            elif b == "9d6da3a2": copy(os.path.join(d, "tree")); r.update(status="OK", note="unstick.gd 9d6da3a2 -> cef3b6ae; ADD the flag unstickexc_v68 true to data/v61/veh.json flags by hand (or env)")
            else: r.update(status="FAIL", note=f"unstick.gd base {b}, want 9d6da3a2: merge by hand")
        elif pat == "PCBATCH":
            for f in ["fps/v66/bfflight/flight.gd", "fps/v66/bfflight/flight.gd.uid", "data/v68/nohandover.json"]:
                src = os.path.join(d, "tree", f)
                if os.path.exists(src) and not DRY: os.makedirs(os.path.dirname(os.path.join(S, f)), exist_ok=True); shutil.copy2(src, os.path.join(S, f))
            copy(os.path.join(d, "tree_c")); notes = []
            fp = os.path.join(S, "data/v66/bfflight.json"); b = open(fp, "rb").read()
            if not DRY: open(fp, "wb").write(b.replace(b"\r\n", b"\n"))
            for df in ["patches/fps__actors__dropship__controller.gd.diff", "patches/fps__v66__bfflight__jetstall.gd.diff", "bfflight_lf.diff"]:
                dp = os.path.join(d, df)
                rc, o = run(["git", "apply", "--check", "--ignore-whitespace", "-p1", "--recount", dp], log)
                if rc == 0:
                    if not DRY: rc, o = run(["git", "apply", "--ignore-whitespace", "-p1", "--recount", dp], log)
                    notes.append(f"{df}: {'applied' if rc == 0 else 'APPLY FAIL'}")
                else:
                    rc2, _ = run(["git", "apply", "--check", "--reverse", "--ignore-whitespace", "-p1", "--recount", dp], log)
                    notes.append(f"{df}: " + ("already in" if rc2 == 0 else "FAIL (see log; take the named hunks by hand)"))
            shas = {f: h8(os.path.join(S, f)) for f in ["fps/v66/bfflight/jetstall.gd", "data/v66/bfflight.json", "fps/v66/bfflight/flight.gd", "fps/v65/dropmode/dropmode.gd", "fps/v68/nohandover/nohandover.gd"]}
            r.update(status="FAIL" if any("FAIL" in n for n in notes) else "OK", note="; ".join(notes) + " | " + json.dumps(shas) + " (want 2f102db9, 6669155e, d505de52, 313f4636, b4ac4285)")
        elif pat == "MOTH68D":
            M = os.path.join(d, "MOTH_V68", "putback"); T = os.path.join(d, "MOTH_V68", "tree"); pre = {}; bad = 0
            for root, _, fs in os.walk(M):
                for f in fs:
                    rel = os.path.relpath(os.path.join(root, f), M); t = os.path.join(S, rel)
                    mt = h8(os.path.join(T, rel)) if os.path.exists(os.path.join(T, rel)) else None
                    cur = h8(t)
                    if cur == h8(os.path.join(root, f)): pre[rel] = "MASTER"
                    elif cur == mt: pre[rel] = "MOTH (already)"
                    else: pre[rel] = "OTHER " + cur; bad += 1
            if bad: r.update(status="FAIL", note="mo00: " + json.dumps(pre) + " -> merge the tagged MOTH hunks by hand for OTHER files")
            else: copy(T); r.update(status="OK", note="mo00: " + json.dumps(pre))
        else:
            for c in copies: copy(os.path.join(d, c))
            rc, o = run(PY + [os.path.join(d, pat), S] + cargs, log)
            if rc == 0:
                if DRY: r.update(status="OK (check)", note=tail(o))
                else:
                    rc2, o2 = run(PY + [os.path.join(d, pat), S] + aargs, log)
                    r.update(status="OK" if rc2 == 0 else ("OK (already)" if any(a in o2 for a in ALREADY) else "FAIL"), note=tail(o2))
            else:
                r.update(status="OK (already)" if any(a in o for a in ALREADY) else "FAIL", note=tail(o))
    except Exception as e:
        r.update(status="FAIL", note=f"driver error {e!r}")
    res.append(r); print(f"{r['status']:13s} {label} | {r.get('note','')[:300]}", flush=True)
    json.dump(res, open(os.path.join(OUT, "res.json"), "w"), indent=1)
bad = [r["label"] for r in res if r["status"] == "FAIL"]
print("\nFOLD_V69:", "PASS" if not bad else "FAIL in " + ", ".join(bad))
print("Next: Bastion FOLD1209 (apply_fold1209.py, last), import pass (extension_list.cfg must list reach_soldier, reach_ai, reach_sight), stage, reach_build V69.")
