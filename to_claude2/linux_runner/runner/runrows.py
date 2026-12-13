#!/usr/bin/env python3
"""Project Reach Linux row runner (fiction: a video game).
Rows file = JSON list of {id, script, args[], env{}, limit_s, mode: headless|xvfb, pass_re, expect: PASS|FAIL, pre[]?, tree?}
Each row: own process group, killed past limit -> HUNG, log capped, one summary line. Never stops on a bad row. --jobs N runs N at once."""
import json, os, re, signal, subprocess, sys, time, argparse, threading, concurrent.futures as cf
ap = argparse.ArgumentParser()
ap.add_argument("rows"); ap.add_argument("--godot", default=os.path.expanduser("~/lr/bin/godot"))
ap.add_argument("--tree", default=os.path.expanduser("~/lr/tree/source"))
ap.add_argument("--out", default=os.path.expanduser("~/lr/out")); ap.add_argument("--only", default="")
ap.add_argument("--base-env", default="", help="PLAY.bat whose set REACH_*= lines go into every row")
ap.add_argument("--cap-kb", type=int, default=2048); ap.add_argument("--jobs", type=int, default=1)
a = ap.parse_args()
rows = json.load(open(a.rows)); os.makedirs(a.out, exist_ok=True)
only = set(x for x in a.only.split(",") if x)
base = {}
if a.base_env:
    for ln in open(a.base_env, errors="replace"):
        m = re.match(r'\s*set\s+"?(REACH_[A-Z0-9_]+)=([^"\r\n]*)"?', ln, re.I)
        if m and m.group(1) not in ("REACH_EXPORTED_V58", "REACH_NET_V67", "REACH_NET_NAME_V67"): base[m.group(1)] = m.group(2)
xvfb = None; lock = threading.Lock(); xlock = threading.Lock(); summary = []
def ensure_xvfb():
    global xvfb
    with xlock:
        if xvfb is None:
            xvfb = subprocess.Popen(["Xvfb", ":99", "-screen", "0", "1600x900x24", "-nolisten", "tcp"],
                                    stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, start_new_session=True)
            time.sleep(1.5)
def one(r):
    rid = r["id"]
    env = dict(os.environ); env.update(base); env.update({k: str(v) for k, v in r.get("env", {}).items()})
    env["REACH_NOGRAB"] = "1"
    tree = r.get("tree", a.tree)
    cmd = [a.godot, "--audio-driver", "Dummy"]
    if r.get("mode", "headless") == "xvfb":
        ensure_xvfb(); env["DISPLAY"] = ":99"
        cmd += ["--rendering-driver", "opengl3", "--windowed", "--resolution", "1280x720"]
    else:
        cmd += ["--headless"]
    cmd += r.get("pre", []) + ["--path", tree, "--script", r["script"], "--"] + r.get("args", [])
    logp = os.path.join(a.out, rid + ".log"); t0 = time.time(); status = None; peak = 0
    with open(logp, "wb") as lf:
        lf.write(("CMD: " + " ".join(cmd) + "\nENV+: " + " ".join("%s=%s" % kv for kv in r.get("env", {}).items()) + "\n").encode())
        p = subprocess.Popen(cmd, cwd=tree, env=env, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, start_new_session=True)
        os.set_blocking(p.stdout.fileno(), False)
        written = 0; tail = []; capped = False; limit = float(r.get("limit_s", 600)); last = 0
        while True:
            chunk = p.stdout.read() or b""
            if chunk:
                for ln in chunk.splitlines(keepends=True):
                    tail.append(ln); tail = tail[-400:]
                    if written < a.cap_kb * 1024: lf.write(ln); written += len(ln)
                    elif not capped: lf.write(b"...[log capped; last 400 lines below]...\n"); capped = True
            if p.poll() is not None and not chunk: break
            if time.time() - t0 > limit:
                os.killpg(p.pid, signal.SIGKILL); status = "HUNG"; p.wait(); break
            if time.time() - last > 2:
                last = time.time()
                try: peak = max(peak, int(open("/proc/%d/statm" % p.pid).read().split()[1]) * 4096 >> 20)
                except Exception: pass
            time.sleep(0.2)
        if capped: lf.writelines(tail)
    text = open(logp, "rb").read().decode("utf-8", "replace")
    m = None
    for m in re.finditer(r["pass_re"], text): pass
    got = status or (("PASS" if re.search(r"\bPASS\b", m.group(0)) else "FAIL" if re.search(r"\bFAIL\b", m.group(0)) else "SKIP") if m else "NOLINE")
    if status is None and got == "NOLINE" and p.returncode not in (0, None): got = "CRASH(rc=%s)" % p.returncode
    exp = r.get("expect", "PASS"); verdict = "OK" if got == exp else "BAD"
    line = "%-4s %-34s got=%-12s want=%-4s %5.0fs %5dMB  %s" % (verdict, rid, got, exp, time.time() - t0, peak, (m.group(0)[:150] if m else ""))
    with lock:
        print(line, flush=True); summary.append(line)
        ok = sum(1 for s in summary if s.startswith("OK"))
        with open(os.path.join(a.out, "SUMMARY.txt"), "w") as f:
            f.write("ROWS %d  OK %d  BAD %d\n" % (len(summary), ok, len(summary) - ok) + "\n".join(summary) + "\n")
todo = [r for r in rows if not only or r["id"] in only]
with cf.ThreadPoolExecutor(a.jobs) as ex: list(ex.map(one, todo))
if xvfb: os.killpg(xvfb.pid, signal.SIGTERM)
