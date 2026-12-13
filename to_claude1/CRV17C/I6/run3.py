import json, os, re, subprocess, sys, time
from concurrent.futures import ThreadPoolExecutor
TREE, LIST, OUT = sys.argv[1:4]
G = os.path.expanduser("~/bin/godot")
gauges = [l.strip() for l in open(LIST) if l.strip()]
def one(job):
    g, k = job
    t0 = time.time()
    try:
        p = subprocess.run([G, "--headless", "--path", TREE, "-s", "res://" + g], capture_output=True, text=True, timeout=300, errors="replace")
        rc, out = p.returncode, p.stdout + p.stderr
    except subprocess.TimeoutExpired as e:
        rc, out = "timeout", (e.stdout or b"").decode("utf-8", "replace") if isinstance(e.stdout, bytes) else (e.stdout or "")
    dt = time.time() - t0
    lines = [l for l in out.splitlines() if re.search(r"\b(PASS|FAIL|RESULT)\b", l) and "LoadLedger" not in l]
    errs = len(re.findall(r"SCRIPT ERROR|Parse Error", out))
    open(os.path.join(OUT, "logs", g.replace("/", "_") + ".%d.log" % k), "w").write(out)
    return {"gauge": g, "run": k, "rc": rc, "s": round(dt, 1), "lines": lines[-40:], "script_errors": errs}
jobs = [(g, k) for k in range(3) for g in gauges]
with ThreadPoolExecutor(3) as ex:
    res = list(ex.map(one, jobs))
json.dump(res, open(os.path.join(OUT, "runs.json"), "w"), indent=1)
print("done", len(res))
