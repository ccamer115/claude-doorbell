# H1: apply every CRV17/CRV17B/CRV17C patch in landing order on a fresh worktree at 8d973774; per patch: apply mode, files, parse errors.
import os, re, subprocess, sys, json, glob
PF = "/mnt/project-files"
WT = "/home/user/g16/h1/wt"
G = "/home/user/g16/godot/Godot_v4.7.2-stable_linux.x86_64"
BASE = "507913b1"
SKIP_PAT = re.compile(r"combined|ALL_CRV17|NOT_FOR_CUT|_on_ALL_|STACK_all_on|MISSING_FROM_I5", re.I)
def sh(c, cwd=WT):
    p = subprocess.run(c, shell=True, cwd=cwd, capture_output=True, text=True)
    return p.returncode, p.stdout + p.stderr
def order():
    out = [("FLYIN_HITCH (on the PC already; CRV17/15's gauge extends it)", [f"{PF}/FLYIN_HITCH/flyhitch_on_ac57a0e2.diff"])]
    def key(n):
        m = re.match(r"(\d+)", n)
        if m:
            return (0, "", int(m.group(1)))
        m = re.match(r"([A-Z]+)(\d+)", n)
        return (1, m.group(1), int(m.group(2))) if m else (2, n, 0)
    for top in ["CRV17", "CRV17B", "CRV17C"]:
        dirs = sorted([d for d in os.listdir(f"{PF}/{top}") if os.path.isdir(f"{PF}/{top}/{d}") and d not in ("BATCH2", "H1")], key=lambda n: (not n.startswith("00"),) + key(n))
        for d in dirs:
            pats = sorted(glob.glob(f"{PF}/{top}/{d}/*.diff") + glob.glob(f"{PF}/{top}/{d}/*.patch"))
            pats = [p for p in pats if not SKIP_PAT.search(os.path.basename(p))]
            if f"{top}/{d}" == "CRV17C/B5":   # STALL50 diff contains the slowlevel gauge: use it INSTEAD (B5 STALL50_README)
                pats = [p for p in pats if "stall50" in p]
            out.append((f"{top}/{d}", pats))
    # landing-order fixes: CRV17B/7+8 were cut on top of CRV17B/9
    names = [o[0] for o in out]
    i7, i9 = names.index("CRV17B/7"), names.index("CRV17B/9")
    out.insert(i7, out.pop(i9))
    return out
NOT_IN_TREE = {"CRV17C/A5": "tool patch on sync's tools/buildloop/reach_build.py (paths without folder); not in the game tree", "CRV17C/B7": "gauge + option diffs are on the 5 pm stack (wreckdig_v70, STACK_CHECK), not on 8d973774", "CRV17C/I2": "PLAY_SAFE.bat patch (sync bats), not in the game tree; checked by I2 own gate", "CRV17C/G1": "DUPLICATE of CRV17C/A6 (same brains.gd fix, conflicts); fold A6 only (coordinator 17:48Z)", "CRV17C/G3": "tool patch on tools/buildloop/reach_build.py (on top of A5); that file is not in the game tree"}
def main():
    if os.path.exists(WT):
        sh(f"git worktree remove --force {WT}", cwd="/home/user/g16/src")
    sh(f"git worktree add -q --detach {WT} {BASE}", cwd="/home/user/g16/src")
    seen = set()
    rows = []
    for name, pats in order():
        if name in NOT_IN_TREE:
            rows.append({"item": name, "status": "NOT IN TREE", "detail": NOT_IN_TREE[name]}); continue
        if not pats:
            rows.append({"item": name, "status": "NO PATCH", "detail": ""}); continue
        for p in pats:
            data = open(p, "rb").read()
            h = hash(data)
            if h in seen:
                rows.append({"item": name, "patch": os.path.basename(p), "status": "SAME AS EARLIER (skipped)"}); continue
            seen.add(h)
            mode = None
            if name == "CRV17C/F10":
                rc, o = sh(f"git apply -p1 --exclude=data/v70/crv17b_c2.json '{p}'")
                if rc == 0:
                    j = json.load(open(f"{WT}/data/v70/crv17b_c2.json")); j["perid_v70"] = True
                    json.dump(j, open(f"{WT}/data/v70/crv17b_c2.json", "w"), indent="\t"); open(f"{WT}/data/v70/crv17b_c2.json", "a").write("\n")
                    mode = "clean, crv17b_c2.json excluded + perid_v70 flag added (I2 rule)"
            for lvl in (() if mode else ("1", "2")):
                rc, o = sh(f"git apply --check -p{lvl} '{p}'")
                if rc == 0:
                    rc, o = sh(f"git apply -p{lvl} '{p}'"); mode = f"clean -p{lvl}"; break
            if mode is None:
                rc, o = sh(f"git apply -3 -p1 '{p}'")
                mode = "3way" if rc == 0 else None
                if rc != 0:
                    rc2, o2 = sh(f"git apply --check -R -p1 '{p}'")
                    if rc2 == 0:
                        rows.append({"item": name, "patch": os.path.basename(p), "status": "ALREADY IN (reverse applies)"}); continue
                    sh("git reset -q --hard HEAD && git clean -fdq -e '*.uid'")
                    rows.append({"item": name, "patch": os.path.basename(p), "status": "CONFLICT", "detail": o.strip().splitlines()[:6]}); continue
            rc, o = sh("git add -A . ':!*.uid' && git -c user.name=h1 -c user.email=h1@local commit -qm " + repr(name + " " + os.path.basename(p)))
            rc, files = sh("git diff --name-only --diff-filter=AM HEAD~1 HEAD")
            gds = [f for f in files.split() if f.endswith(".gd")]
            rows.append({"item": name, "patch": os.path.basename(p), "status": mode, "files": len(files.split()), "gd": gds})
    json.dump(rows, open("/home/user/g16/h1/apply.json", "w"), indent=1)
    for r in rows:
        print(r["item"], r.get("patch", ""), r["status"], r.get("files", ""), r.get("detail", ""))
main()
