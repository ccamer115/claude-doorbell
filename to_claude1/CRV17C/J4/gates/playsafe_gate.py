"""playsafe_gate.py (CRV17C I2): every V70-era switch folded ON in data must have a PLAY_SAFE.bat line that turns it off, and that line must
really turn it off. Fiction: a video game. Tooling only.

  python -I playsafe_gate.py <tree> <PLAY_SAFE.bat> [--base COMMIT] [--godot GODOT] [--other BAT ...] [--fix OUT.bat] [--table OUT.md]

1. Switches: every flag in data/v70/*.json, plus every *_v70 flag that the stack added to any other data json (git diff --base..HEAD).
2. Env name: REACH_<FLAG upper case>; the reader is the .gd that reads that env (literal) or composes "REACH_" + name.to_upper() in the
   function that also reads the flag's json. A flag with no reader found is a FAIL (the switch can't be turned off by env at all).
3. Static: PLAY_SAFE.bat has set "ENV=off" (else MISSING). Other bats (--other) must not set it to off (else STRAY: they'd ship it off).
4. Runtime (--godot): one Godot run per switch, env exactly as the bat sets it for that one name and nothing else, calls the reader:
   want OFF. Plus one run with no env at all: want ON (the data default). This is "the line really turns it off".
5. --fix: writes a PLAY_SAFE.bat with the missing lines added after the last set line (CRLF kept).
--exempt FLAG: a switch that exists to make PLAY_SAFE itself safer (default: brainsafe_v70, A6: it makes PLAY_SAFE's REACH_BRAINTHREADS_V66=off
   really stop the brain pool; an =off line in PLAY_SAFE would start the pool again). An exempt switch must NOT be off in PLAY_SAFE and must read ON.
Exit 0 = every switch has a line and each line turns its switch off.
"""
import json, os, re, subprocess, sys, tempfile, glob

SET_RE = re.compile(r'^\s*set\s+"([A-Za-z0-9_]+)=([^"]*)"', re.I)


def git(tree, *a):
    return subprocess.run(["git", "-C", tree] + list(a), capture_output=True, text=True).stdout


def switches(tree, base):
    out = []   # (flag, json res path)
    jsons = sorted(glob.glob(os.path.join(tree, "data", "v70", "*.json")))
    if base:
        for f in git(tree, "diff", "--name-only", base, "HEAD", "--", "data").split():
            if f.endswith(".json") and not f.startswith("data/v70/"):
                jsons.append(os.path.join(tree, f))
    for j in jsons:
        try:
            d = json.load(open(j, encoding="utf-8"))
        except Exception as e:
            out.append(("?BADJSON?", os.path.relpath(j, tree), str(e)))
            continue
        fl = d.get("flags", {}) if isinstance(d, dict) else {}
        rel = os.path.relpath(j, tree).replace(os.sep, "/")
        for k, v in fl.items():
            if k.startswith("_"):
                continue
            if rel.startswith("data/v70/") or k.endswith("_v70"):
                out.append((k, rel, bool(v)))
    return out


def gd_files(tree):
    for root, _, names in os.walk(os.path.join(tree, "fps")):
        for n in names:
            if n.endswith(".gd"):
                yield os.path.join(root, n)


def funcs(src):
    """[(name, args, body)] of top-level static funcs"""
    out = []
    lines = src.split("\n")
    i = 0
    while i < len(lines):
        m = re.match(r'^static func (\w+)\(([^)]*)\)', lines[i])
        if m:
            j = i + 1
            while j < len(lines) and (lines[j].startswith("\t") or lines[j].strip() == "" or lines[j].startswith("#")):
                j += 1
            out.append((m.group(1), m.group(2).strip(), "\n".join(lines[i:j])))
            i = j
        else:
            i += 1
    return out


def reader_for(tree, flag, jrel, cache):
    env = "REACH_" + flag.upper()
    lit = '"%s"' % env
    best = None
    for f in cache:
        src = cache[f]
        if lit in src:
            for name, args, body in funcs(src):
                if lit in body and "-> bool" in body.split("\n")[0]:
                    return os.path.relpath(f, tree).replace(os.sep, "/"), name, args, "literal"
            best = best or (os.path.relpath(f, tree).replace(os.sep, "/"), None, None, "literal outside a static func")
    for f in cache:
        src = cache[f]
        if ("res://" + jrel) in src or (jrel.startswith("data/v67/dropin") and False):
            const = re.search(r'const NAME\s*:?=\s*"([^"]+)"', src)
            for name, args, body in funcs(src):
                if '"REACH_" + ' in body and args:
                    return os.path.relpath(f, tree).replace(os.sep, "/"), name, args, "composed"
                if '"REACH_" + NAME' in body and not args and const and const.group(1) == flag:
                    return os.path.relpath(f, tree).replace(os.sep, "/"), name, "", "composed NAME"
    return best or (None, None, None, "no reader reads " + env)


def bat_sets(path):
    t = open(path, encoding="utf-8", errors="replace", newline="").read()
    d = {}
    for l in t.splitlines():
        m = SET_RE.match(l)
        if m:
            d[m.group(1).upper()] = m.group(2)
    return d, t


PROBE = r'''extends SceneTree
func _initialize():
	var r = load(OS.get_environment("PG_READER"))
	var fn := OS.get_environment("PG_FUNC")
	var arg := OS.get_environment("PG_ARG")
	var v = r.call(fn, arg) if arg != "" else r.call(fn)
	print("PGRESULT %s" % ("ON" if bool(v) else "OFF"))
	quit()
'''


def probe(godot, tree, reader, fn, arg, env):
    pd = os.path.join(tree, "tests", "_playsafe_gate")
    os.makedirs(pd, exist_ok=True)
    open(os.path.join(pd, "probe.gd"), "w").write(PROBE)
    e = {k: v for k, v in os.environ.items() if not (k.startswith("REACH_") and k.endswith("_V70")) and not k.startswith("REACH_CRV")}
    e.update(env)
    e.update({"PG_READER": "res://" + reader, "PG_FUNC": fn, "PG_ARG": arg})
    r = subprocess.run([godot, "--headless", "--path", tree, "-s", "res://tests/_playsafe_gate/probe.gd"], capture_output=True, text=True, env=e, timeout=180)
    m = re.search(r"PGRESULT (ON|OFF)", r.stdout)
    return m.group(1) if m else "ERROR"


def main(a):
    if len(a) < 2:
        print(__doc__)
        return 2
    tree, bat = a[0], a[1]
    base = a[a.index("--base") + 1] if "--base" in a else None
    godot = a[a.index("--godot") + 1] if "--godot" in a else None
    others = [a[i + 1] for i, x in enumerate(a) if x == "--other"]
    cache = {f: open(f, encoding="utf-8", errors="replace").read() for f in gd_files(tree)}
    sets, text = bat_sets(bat)
    other_sets = {o: bat_sets(o)[0] for o in others}
    exempt = [a[i + 1] for i, x in enumerate(a) if x == "--exempt"] or ["brainsafe_v70"]
    rows, bad, missing = [], 0, []
    for sw in switches(tree, base):
        if sw[0] == "?BADJSON?":
            rows.append({"flag": sw[1], "verdict": "FAIL bad json: " + sw[2]})
            bad += 1
            continue
        flag, jrel, default = sw
        env = "REACH_" + flag.upper()
        rf, fn, args, how = reader_for(tree, flag, jrel, cache)
        row = {"flag": flag, "json": jrel, "data": "ON" if default else "off", "env": env, "reader": rf, "func": fn, "how": how,
               "playsafe": sets.get(env, "")}
        probs = []
        if rf is None or fn is None:
            probs.append("no reader (" + how + ")")
        want_off = default and flag not in exempt
        row["exempt"] = flag in exempt
        if flag in exempt and sets.get(env, "").lower() == "off":
            probs.append("EXEMPT but PLAY_SAFE turns it off (that undoes PLAY_SAFE's own safety)")
        if want_off and sets.get(env, "").lower() != "off":
            probs.append("MISSING in PLAY_SAFE" if env not in sets else "PLAY_SAFE sets %s" % sets[env])
            missing.append(env)
        for o, s in other_sets.items():
            if s.get(env, "").lower() == "off":
                probs.append("STRAY off in " + os.path.basename(o))
        if godot and fn:
            arg = flag if args else ""
            line_env = {env: sets[env]} if env in sets else {}
            row["with_line"] = probe(godot, tree, rf, fn, arg, line_env)
            row["no_env"] = probe(godot, tree, rf, fn, arg, {})
            if want_off and row["with_line"] != "OFF":
                probs.append("the PLAY_SAFE line leaves it %s" % row["with_line"])
            if flag in exempt and row["with_line"] != "ON":
                probs.append("the PLAY_SAFE line leaves it %s" % row["with_line"])
            if row["no_env"] != ("ON" if default else "OFF"):
                probs.append("no env gives %s, data says %s" % (row["no_env"], row["data"]))
        row["verdict"] = "OK" if not probs else "FAIL " + "; ".join(probs)
        bad += 1 if probs else 0
        rows.append(row)
        print("PLAYSAFE %-22s %-28s %s" % (flag, env, row["verdict"]))
    if "--fix" in a:
        out = a[a.index("--fix") + 1]
        nl = "\r\n" if "\r\n" in text else "\n"
        lines = text.split(nl)
        last = max(i for i, l in enumerate(lines) if SET_RE.match(l))
        add = ['rem CRV17/17B/17C (V70) switches: PLAY_SAFE turns every one off (playsafe_gate.py, I2)'] + ['set "%s=off"' % e for e in missing]
        lines = lines[:last + 1] + add + lines[last + 1:]
        open(out, "w", encoding="utf-8", newline="").write(nl.join(lines))
        print("FIXED BAT written: %s (+%d lines)" % (out, len(missing)))
    if "--table" in a:
        t = ["| flag | data | env | PLAY_SAFE | reader | with the line | no env | verdict |", "|---|---|---|---|---|---|---|---|"]
        for r in rows:
            t.append("| %s | %s | %s | %s | %s %s | %s | %s | %s |" % (r.get("flag"), r.get("data", ""), r.get("env", ""), r.get("playsafe", "") or "-",
                     r.get("reader", ""), (r.get("func") or "") + "()", r.get("with_line", "-"), r.get("no_env", "-"), r["verdict"]))
        open(a[a.index("--table") + 1], "w").write("\n".join(t) + "\n")
    print("PLAYSAFE RESULT %s: %d switches, %d failing, %d missing PLAY_SAFE lines" % ("GREEN" if bad == 0 else "RED", len(rows), bad, len(missing)))
    return 0 if bad == 0 else 1


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
