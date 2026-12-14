import sys, os, re, json, subprocess, time
from concurrent.futures import ThreadPoolExecutor
sys.path.insert(0, "/root/w/u6/tools/v70/covmap")
import covmap
G = "/root/w/rs"; OUT = "/tmp/u6/gr"
only = set(sys.argv[1:])
C="/tmp/u6/gr/swrows.json"
if os.path.exists(C): sw_rows = json.load(open(C))
else:
    sw_rows, _ = covmap.collect(G); json.dump(sw_rows, open(C, "w"))
FAILRE = re.compile(r'(?m)(^\s*\[FAIL\]|:\s*FAIL\b|\bFAIL\s*\(|\bVERDICT\W+FAIL|\bRESULT\W+FAIL|^\s*FAIL\b|\bRED-EXPECTED\b|SCRIPT ERROR|Parse Error)')
PASSRE = re.compile(r'\bPASS(ED)?\b|\bOK\b')
def plan(sw, t):
    src = open(os.path.join(G, t), errors="replace").read()
    stem = sw[:-4]; env = "REACH_" + sw.upper()
    if t.endswith(".sh"):
        return {"kind": "sh", "on": ["bash", t], "red": None, "renv": {env: "off"}, "src": src}
    flags = ["--headless"]; on_args = []; red_args = None
    m = re.search(r'godot ([^\n`]*?)(?:--script|-s) res://' + re.escape(t) + r'([^\n`]*)', src)
    if m:
        pre = m.group(1)
        mf = re.search(r'--fixed-fps \d+', pre); flags += mf.group(0).split() if mf else []
        if "--audio-driver Dummy" in pre: flags += ["--audio-driver", "Dummy"]
        tail = m.group(2)
        for b in re.findall(r'\[([^\]]*)\]', tail):
            if re.search(r'control|red|off', b) and red_args is None:
                red_args = [x for x in b.split() if x != "--" and "<" not in x]
                red_args = [x.split("|")[0] for x in red_args]
        rest = re.sub(r'\[[^\]]*\]', '', tail)
        on_args = [x for x in rest.split() if x != "--" and "<" not in x and x.startswith("--")]
        on_args = [x.split("|")[0] for x in on_args]
    renv = {}
    if not red_args: red_args = None
    if red_args is None and re.search(r'REACH_(' + re.escape(sw.upper()) + r'|<NAME>_V70)["\']?\s*[=,]?\s*["\']?off|' + re.escape(env) + r' / |red of each is its switch OFF by env', src):
        red_args = []; renv = {env: "off"}
    if red_args is None:
        if re.search(r'"--red"|--red\b', src): red_args = ["--red"]
        elif re.search(r'"red" in OS.get_cmdline_user_args', src): red_args = ["red"]
        elif "--control" in src:
            mc = re.search(r'--control=([a-z0-9_]+)', src); red_args = ["--control=" + (mc.group(1) if mc else "off")]
        else:
            red_args = []; renv = {env: "off"}
    cmd = ["godot"] + flags + ["--path", ".", "--script", "res://" + t]
    return {"kind": "gd", "on": cmd + (["--"] + on_args if on_args else []),
            "red": cmd + (["--"] + on_args + red_args if (on_args or red_args) else []), "renv": renv, "src": src}
def pick(r):
    stem = r["switch"][:-4]
    c = r["reds"]
    def score(t):
        d = t.split("/")[1]
        return (0 if stem.replace("_", "") in d.replace("_", "") else 1, 0 if t.endswith(".gd") else 1, 0 if re.search(r'/(g_|probe_|ri_|gauge)', t) else 1, t)
    return sorted(c, key=score)[0] if c else None
def run(cmd, env, tag):
    e = dict(os.environ); e.update(env)
    t0 = time.time()
    try:
        p = subprocess.run(cmd, cwd=G, env=e, capture_output=True, text=True, timeout=int(os.environ.get("GRUN_T","120")), errors="replace")
        out, rc = p.stdout + p.stderr, p.returncode
    except subprocess.TimeoutExpired as x:
        out, rc = (x.stdout or b"").decode(errors="replace") if isinstance(x.stdout, bytes) else (x.stdout or ""), "TIMEOUT"
    open(os.path.join(OUT, tag + ".txt"), "w").write(" ".join(cmd) + " ENV " + json.dumps(env) + "\n" + out + "\nRC=%s\n" % rc)
    fail = bool(FAILRE.search(out)) or rc not in (0, 134)
    return {"rc": rc, "fail": fail, "pass": (not fail) and bool(PASSRE.search(out)), "secs": round(time.time() - t0)}
def job(r):
    sw = r["switch"]; t = pick(r)
    if not t: return {"switch": sw, "gauge": None, "state": r["state"]}
    p = plan(sw, t)
    on = run(p["on"], {}, sw + "_on")
    red = run(p["red"], p["renv"], sw + "_red") if p["red"] else None
    return {"switch": sw, "gauge": t, "on_cmd": " ".join(p["on"][1:]), "red_how": (" ".join(p["red"][p["red"].index("--script")+2:]) if p["red"] else "") + " " + " ".join("%s=%s" % kv for kv in p["renv"].items()), "on": on, "red": red}
rows = [r for r in sw_rows if not only or r["switch"] in only]
res = []
with ThreadPoolExecutor(int(os.environ.get('GRUN_J','3'))) as ex:
    for x in (f.result() for f in __import__('concurrent.futures').futures.as_completed([ex.submit(job, r) for r in rows])):
        res.append(x); print(json.dumps(x), flush=True)
json.dump(res, open(os.path.join(OUT, "results2%s.json" % ("_part" if only else "")), "w"), indent=1)
