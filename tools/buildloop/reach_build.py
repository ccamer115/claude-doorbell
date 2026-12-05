"""reach_build.py: one tool for the Project Reach build loop on the PC (5 Dec 2026). Fiction: a video game.

  python -I reach_build.py <manifest.json> plan            dry run: sha checks + every bat's changed lines, nothing copied
  python -I reach_build.py <manifest.json> cut             build the folder (hard links, bats, pck copy + overlay)
  python -I reach_build.py <manifest.json> firewall        kick the firewall allow task (warning only)
  python -I reach_build.py <manifest.json> smoke           headless launch check per bat, drop-in cleared, 0 script errors
  python -I reach_build.py <manifest.json> perf            perf gate: build vs control arm, alternating, one exclusive hold each
  python -I reach_build.py <manifest.json> report          README + the "play THIS one" line from BUILD_RESULT.json
  python -I reach_build.py <manifest.json> all             plan, cut, firewall, smoke, perf, report; stops at the first red
  python -I reach_build.py selftest                        every gate fails once on purpose (no game needed)

Results of every stage land in <out folder>/BUILD_RESULT.json (the tracker update reads that file).
Manifest keys: see example_manifest.json. Paths may be absolute or relative to "root".
"""
import datetime, hashlib, json, os, re, shutil, statistics, subprocess, sys, tempfile

HERE = os.path.dirname(os.path.abspath(__file__))
SET_RE = re.compile(r'^(\s*set\s+")([A-Za-z0-9_]+)=([^"]*)(".*)$', re.I)
DEFAULT_SMOKE_ENV = {"REACH_DROPIN_V67": "off", "REACH_BASEDROP_V67": "off", "REACH_NOGRAB": "1"}


class Red(Exception):
    pass


def sha(p):
    h = hashlib.sha256()
    with open(p, "rb") as f:
        for b in iter(lambda: f.read(1 << 20), b""):
            h.update(b)
    return h.hexdigest()


def walk(tree, skip_top=()):
    for root, _, names in os.walk(tree):
        rel_root = os.path.relpath(root, tree)
        if rel_root != "." and rel_root.split(os.sep)[0] in skip_top:
            continue
        for nm in sorted(names):
            full = os.path.join(root, nm)
            yield os.path.relpath(full, tree).replace(os.sep, "/"), full


class Build:
    def __init__(self, mpath):
        self.m = json.load(open(mpath, encoding="utf-8"))
        self.root = self.m["root"]
        self.base = self.p(self.m["base_build"])
        self.out = self.p(self.m["out_build"])
        self.bats = self.m.get("bats") or sorted(n for n in os.listdir(self.base) if n.lower().endswith(".bat"))
        self.pck = self.m.get("pck", "ProjectReach.pck")
        self.exe = self.m.get("exe", "ProjectReach.exe")
        self.result_path = os.path.join(self.out, "BUILD_RESULT.json")

    def p(self, x):
        return x if os.path.isabs(x) else os.path.join(self.root, x)

    # ---------- result file
    def load_result(self):
        if os.path.exists(self.result_path):
            return json.load(open(self.result_path, encoding="utf-8"))
        return {"name": self.m["name"], "out": self.out, "base": self.base, "stages": {}}

    def save_stage(self, stage, data):
        if not os.path.isdir(self.out):
            return
        r = self.load_result()
        data["utc"] = datetime.datetime.now(datetime.timezone.utc).strftime("%Y-%m-%dT%H:%MZ")
        r["stages"][stage] = data
        json.dump(r, open(self.result_path, "w", encoding="utf-8"), indent=1)

    # ---------- overlays: sha checks + one merged file map
    def overlay_map(self):
        files, notes = {}, []
        for ov in self.m.get("overlays", []):
            tree = self.p(ov["path"])
            if not os.path.isdir(tree):
                raise Red("overlay folder missing: %s" % tree)
            seen = {}
            for rel, full in walk(tree, tuple(ov.get("skip_top", ()))):
                seen[rel] = (full, sha(full))
            for rel, want in ov.get("expect", {}).items():
                if rel not in seen:
                    raise Red("%s: expected file missing: %s" % (ov["path"], rel))
                if not seen[rel][1].startswith(want.lower()):
                    raise Red("%s: sha mismatch %s (want %s, got %s)" % (ov["path"], rel, want, seen[rel][1][:12]))
            for rel, (full, h) in seen.items():
                if rel in files and files[rel][1] != h:
                    if rel not in ov.get("overrides", []):
                        raise Red("two packages ship different %s (%s then %s). List it under \"overrides\" in the later one if that is meant."
                                  % (rel, files[rel][2], ov["path"]))
                    notes.append("%s: %s overrides %s" % (rel, ov["path"], files[rel][2]))
                files[rel] = (full, h, ov["path"])
            if not seen:
                raise Red("overlay is empty: %s" % tree)
        return files, notes

    # ---------- bats
    def bat_text(self, name):
        t = open(os.path.join(self.base, name), encoding="utf-8", errors="replace", newline="").read()
        nl = "\r\n" if "\r\n" in t else "\n"
        lines = t.split(nl)
        per = self.m.get("per_bat", {}).get(name, {})
        want = {}
        for k in self.m.get("switches_on", []) + per.get("on", []):
            want[k] = "on"
        for k in self.m.get("switches_off", []) + per.get("off", []):
            want[k] = "off"
        want.update(self.m.get("sets", {}))
        want.update(per.get("sets", {}))
        for k in per.get("leave", []):
            want.pop(k, None)
        changes, last = [], None
        for i, l in enumerate(lines):
            mt = SET_RE.match(l)
            if not mt:
                continue
            last = i
            k = mt.group(2)
            if k in want:
                if mt.group(3) != want[k]:
                    changes.append("%s: %s -> %s" % (k, mt.group(3), want[k]))
                    lines[i] = "%s%s=%s%s" % (mt.group(1), k, want[k], mt.group(4))
                del want[k]
        if want and last is None:
            raise Red("%s has no set \"KEY=value\" line to add after" % name)
        add = []
        for k, v in want.items():
            add.append('set "%s=%s"' % (k, v))
            changes.append("%s: (new) %s" % (k, v))
        if add:
            lines = lines[:last + 1] + add + lines[last + 1:]
        return nl.join(lines), changes

    @staticmethod
    def bat_env(text):
        env = {}
        for l in text.splitlines():
            mt = SET_RE.match(l)
            if mt:
                env[mt.group(2)] = mt.group(3)
        return env

    # ---------- stages
    def plan(self, quiet=False):
        for nm in (self.pck, self.exe):
            if not os.path.exists(os.path.join(self.base, nm)):
                raise Red("base build lacks %s: %s" % (nm, self.base))
        if os.path.exists(self.out):
            raise Red("out folder already exists (never overwrite a build): %s" % self.out)
        files, notes = self.overlay_map()
        texts = {}
        for b in self.bats:
            texts[b], ch = self.bat_text(b)
            if not quiet:
                print("== %s: %d changed line(s)" % (b, len(ch)))
                for c in ch:
                    print("   ", c)
        if not quiet:
            print("overlay: %d file(s) from %d package(s)" % (len(files), len(self.m.get("overlays", []))))
            for n in notes:
                print("   note:", n)
            print("PLAN GREEN: nothing copied")
        return files, notes, texts

    def cut(self):
        files, notes, texts = self.plan(quiet=True)
        os.makedirs(self.out)
        skip = {self.pck.lower()} | {b.lower() for b in self.bats}
        linked = []
        for nm in sorted(os.listdir(self.base)):
            s = os.path.join(self.base, nm)
            if nm.lower() in skip or not os.path.isfile(s) or nm.lower().endswith(".bat") or nm.lower().startswith("readme") \
                    or nm == "BUILD_RESULT.json":
                continue
            try:
                os.link(s, os.path.join(self.out, nm))
            except OSError:
                shutil.copyfile(s, os.path.join(self.out, nm))
            linked.append(nm)
        for b, t in texts.items():
            open(os.path.join(self.out, b), "w", encoding="utf-8", newline="").write(t)
        ov = os.path.join(self.out, "_overlay")
        for rel, (full, _, _) in files.items():
            d = os.path.join(ov, rel.replace("/", os.sep))
            os.makedirs(os.path.dirname(d), exist_ok=True)
            shutil.copyfile(full, d)
        outpck = os.path.join(self.out, self.pck)
        print("copying the base pck ...", flush=True)
        shutil.copyfile(os.path.join(self.base, self.pck), outpck)
        if files:
            tool = self.p(self.m["patchpck"])
            r = subprocess.run([sys.executable, "-I", tool, "--base", outpck, "--out", outpck, "--overlay", ov, "--all"],
                               capture_output=True, text=True)
            if r.returncode != 0:
                raise Red("patchpck failed rc=%d: %s %s" % (r.returncode, r.stdout[-400:], r.stderr[-400:]))
        if not self.m.get("keep_overlay"):
            shutil.rmtree(ov, ignore_errors=True)
        self.save_stage("cut", {"verdict": "GREEN", "linked": linked, "bats": self.bats, "notes": notes,
                                "pck_bytes": os.path.getsize(outpck),
                                "overlay": {rel: [h[:16], src] for rel, (_, h, src) in sorted(files.items())},
                                "bat_changes": {b: self.bat_text(b)[1] for b in self.bats}})
        print("CUT GREEN:", self.out)

    def firewall(self):
        task = self.m.get("firewall_task", "Project Reach Firewall Allow")
        r = subprocess.run(["schtasks", "/run", "/tn", task], capture_output=True, text=True)
        ok = r.returncode == 0
        self.save_stage("firewall", {"verdict": "GREEN" if ok else "WARN", "detail": (r.stdout + r.stderr).strip()[-200:]})
        print("FIREWALL", "GREEN" if ok else "WARN (task did not start; LAN join may be blocked): " + (r.stdout + r.stderr).strip()[-200:])

    def run_game(self, lock, label, folder, env, args, log, timeout_s):
        # the exported exe prints nothing to stdout on Windows: the game writes its own log next to ours
        glog = log + ".godot.log"
        for f in (log, glog):
            if os.path.exists(f):
                os.remove(f)
        cut_at = args.index("--") if "--" in args else len(args)
        args = args[:cut_at] + ["--log-file", glog] + args[cut_at:]
        args = [x.replace("{root}", self.root) for x in args]
        logs_dir = os.path.dirname(log)
        ef = tempfile.NamedTemporaryFile("w", suffix=".env", delete=False, encoding="utf-8", newline="\n")
        for k, v in env.items():
            ef.write("%s=%s\n" % (k, str(v).replace("{logs}", logs_dir).replace("{root}", self.root)))
        ef.close()
        cmd = [self.m.get("bash", "bash"), os.path.join(HERE, "run_one.sh"), lock, label, self.root, folder, ef.name, log, str(timeout_s),
               self.exe, "--"] + args
        r = subprocess.run(cmd, capture_output=True, text=True)
        os.unlink(ef.name)
        text = ""
        for f in (glog, log):
            if os.path.exists(f):
                text += open(f, encoding="utf-8", errors="replace").read() + "\n"
        return r.returncode, text

    def smoke(self):
        s = self.m["smoke"]
        logs = os.path.join(self.out, "_logs")
        os.makedirs(logs, exist_ok=True)
        rows, red = [], False
        for b in s.get("bats") or self.bats:
            env = self.bat_env(open(os.path.join(self.out, b), encoding="utf-8", errors="replace").read())
            env.update(DEFAULT_SMOKE_ENV)
            env.update(s.get("env", {}))
            env["REACH_SETTINGS_DIR"] = os.path.join(logs, "_settings")
            env["REACH_SAVES_ROOT_V53"] = os.path.join(logs, "_saves")
            label = "smoke_" + os.path.splitext(b)[0]
            log = os.path.join(logs, label + ".txt")
            rc, text = self.run_game("shared", label, self.out, env,
                                     ["--headless", "--fixed-fps", "60", "--script", s["probe"], "--"] + s.get("args", []), log,
                                     s.get("timeout_s", 590))
            row = smoke_verdict(text, rc, s.get("pass_regex"))
            row["bat"] = b
            rows.append(row)
            red = red or row["verdict"] != "GREEN"
            print("SMOKE %s %s rc=%s script_errors=%s %s" % (b, row["verdict"], rc, row["script_errors"], row.get("why", "")))
        self.save_stage("smoke", {"verdict": "RED" if red else "GREEN", "runs": rows})
        if red:
            raise Red("launch check red")

    def perf(self):
        g = self.m["perf"]
        logs = os.path.join(self.out, "_logs")
        os.makedirs(logs, exist_ok=True)
        arms = {"control": self.p(g["control_build"]), "build": self.out}
        vals = {"control": [], "build": []}
        notes = []
        busy = busy_check(g.get("busy_processes", []), g.get("busy_cmd"))
        if busy:
            self.save_stage("perf", {"verdict": "CONTENDED", "why": busy})
            raise Red("PC is busy, perf gate not run: " + busy)
        for rep in range(1, g.get("reps", 3) + 1):
            for arm in ("control", "build"):
                bat = g.get("bat", "PLAY.bat")
                env = self.bat_env(open(os.path.join(arms[arm], bat), encoding="utf-8", errors="replace").read())
                env.update(g.get("env", {}))
                env["REACH_SETTINGS_DIR"] = os.path.join(logs, "_settings")
                env["REACH_SAVES_ROOT_V53"] = os.path.join(logs, "_saves")
                label = "perf_%s_r%d" % (arm, rep)
                log = os.path.join(logs, label + ".txt")
                rc, txt = self.run_game("exclusive", label, arms[arm], env, list(g["args"]), log, g.get("timeout_s", 900))
                mt = re.findall(g["metric_regex"], txt)
                if not mt:
                    notes.append("%s: no metric line (rc=%s)" % (label, rc))
                    continue
                vals[arm].append(float(mt[-1]))
                print("PERF %s %.3f" % (label, vals[arm][-1]), flush=True)
        v = perf_verdict(vals["control"], vals["build"], g.get("tolerance", 0.05), g.get("min_reps", 2))
        v.update({"control_runs": vals["control"], "build_runs": vals["build"], "notes": notes, "metric": g.get("metric_name", "frame ms")})
        self.save_stage("perf", v)
        print("PERF %s: %s" % (v["verdict"], v["why"]))
        if v["verdict"] != "GREEN":
            raise Red("perf gate " + v["verdict"])

    def report(self):
        r = self.load_result()
        st = r["stages"]
        lines = ["%s (%s)" % (self.m["name"], os.path.basename(self.out)), "Base: %s" % os.path.basename(self.base), ""]
        for k in ("cut", "firewall", "smoke", "perf"):
            if k in st:
                lines.append("%-9s %s  %s" % (k, st[k]["verdict"], st[k].get("why", "")))
        if "cut" in st:
            lines += ["", "Bat changes:"] + ["  %s: %s" % (b, "; ".join(c) or "none") for b, c in st["cut"]["bat_changes"].items()]
        lines += ["", self.m.get("notes", "")]
        open(os.path.join(self.out, "README_%s.txt" % self.m["name"]), "w", encoding="utf-8").write("\n".join(lines))
        need = [k for k in ("cut", "smoke", "perf") if k in self.m or k == "cut"]
        green = all(st.get(k, {}).get("verdict") == "GREEN" for k in need)
        r["play_line"] = ("Costa, play THIS one: %s" % os.path.join(self.out, self.m.get("play_bat", "PLAY.bat"))) if green else \
            "NOT ready to play: " + ", ".join("%s %s" % (k, st.get(k, {}).get("verdict", "not run")) for k in need)
        json.dump(r, open(self.result_path, "w", encoding="utf-8"), indent=1)
        print(r["play_line"])


def smoke_verdict(log, rc, pass_regex=None):
    errs = len(re.findall(r"SCRIPT ERROR|Parse Error", log))
    row = {"rc": rc, "script_errors": errs, "verdict": "GREEN"}
    if errs:
        row.update(verdict="RED", why="%d script/parse error(s)" % errs)
    elif pass_regex and [x for x in ([pass_regex] if isinstance(pass_regex, str) else pass_regex) if not re.search(x, log)]:
        row.update(verdict="RED", why="pass line not found: %s"
                   % [x for x in ([pass_regex] if isinstance(pass_regex, str) else pass_regex) if not re.search(x, log)][0])
    elif not log.strip():
        row.update(verdict="RED", why="empty log (game did not start)")
    elif rc not in (0,) and not pass_regex:
        row.update(verdict="RED", why="exit code %s" % rc)
    return row


def perf_verdict(control, build, tol, min_reps=2):
    if len(control) < min_reps or len(build) < min_reps:
        return {"verdict": "INCOMPLETE", "why": "need %d runs per arm, got control %d build %d" % (min_reps, len(control), len(build))}
    c, b = statistics.median(control), statistics.median(build)
    ratio = b / c
    ok = ratio <= 1 + tol
    return {"verdict": "GREEN" if ok else "RED", "control_median": c, "build_median": b, "ratio": round(ratio, 4),
            "why": "build %.3f vs control %.3f in the same hold (%+.1f %%, limit +%.0f %%)" % (b, c, (ratio - 1) * 100, tol * 100)}


def busy_check(names, cmd=None):
    if not names:
        return ""
    try:
        out = subprocess.run(cmd or ["tasklist", "/fo", "csv", "/nh"], capture_output=True, text=True).stdout.lower()
    except OSError as e:
        return "could not list processes: %s" % e
    hit = [n for n in names if n.lower() in out]
    return ("running: " + ", ".join(hit)) if hit else ""


def selftest():
    """Every gate red once on purpose, then green. No game needed."""
    t = tempfile.mkdtemp(prefix="rbself_")
    base = os.path.join(t, "Test Builds", "BASE")
    os.makedirs(base)
    for nm, body in (("ProjectReach.exe", b"exe"), ("ProjectReach.pck", b"GDPC"), ("x.dll", b"dll")):
        open(os.path.join(base, nm), "wb").write(body)
    open(os.path.join(base, "PLAY.bat"), "w", newline="").write('@echo off\r\nset "REACH_A_V67=on"\r\nset "REACH_B_V67=on"\r\nstart ProjectReach.exe\r\n')
    for pk, body in (("p1", "one"), ("p2", "two")):
        os.makedirs(os.path.join(t, pk, "fps"))
        open(os.path.join(t, pk, "fps", "a.gd"), "w").write(body)
    good = hashlib.sha256(b"one").hexdigest()[:12]
    fake = os.path.join(t, "fakepatch.py")
    open(fake, "w").write("import sys\nopen(sys.argv[sys.argv.index('--out')+1],'ab').write(b'+ov')\n")

    def mk(**kw):
        m = {"name": "SELF", "root": t, "base_build": "Test Builds/BASE", "out_build": "Test Builds/OUT", "patchpck": fake,
             "overlays": [{"path": "p1", "expect": {"fps/a.gd": good}}], "switches_on": ["REACH_C_V68"], "switches_off": ["REACH_B_V67"]}
        m.update(kw)
        pth = os.path.join(t, "m.json")
        json.dump(m, open(pth, "w"))
        return Build(pth)

    def expect_red(name, fn, needle):
        try:
            fn()
        except Red as e:
            assert needle in str(e), (name, str(e))
            print("red as meant:", name, "|", str(e)[:90])
            return
        raise SystemExit("SELFTEST FAIL: %s stayed green" % name)

    expect_red("sha mismatch", lambda: mk(overlays=[{"path": "p1", "expect": {"fps/a.gd": "deadbeef"}}]).plan(True), "sha mismatch")
    expect_red("missing file", lambda: mk(overlays=[{"path": "p1", "expect": {"fps/zz.gd": good}}]).plan(True), "missing")
    expect_red("package clash", lambda: mk(overlays=[{"path": "p1"}, {"path": "p2"}]).plan(True), "two packages")
    expect_red("missing overlay", lambda: mk(overlays=[{"path": "nope"}]).plan(True), "overlay folder missing")
    mk(overlays=[{"path": "p1"}, {"path": "p2", "overrides": ["fps/a.gd"]}]).plan(True)
    b = mk()
    b.cut()
    bat = open(os.path.join(b.out, "PLAY.bat"), newline="").read()
    assert 'set "REACH_B_V67=off"\r\n' in bat and 'set "REACH_C_V68=on"\r\nstart' in bat and 'set "REACH_A_V67=on"' in bat, bat
    assert open(os.path.join(b.out, "ProjectReach.pck"), "rb").read() == b"GDPC+ov"
    assert open(os.path.join(base, "ProjectReach.pck"), "rb").read() == b"GDPC", "base pck touched"
    expect_red("out exists", lambda: mk().cut(), "already exists")
    assert smoke_verdict("boot ok\nSMOKE PASS", 0, "SMOKE PASS")["verdict"] == "GREEN"
    assert smoke_verdict("A PASS\nB PASS", 0, ["A PASS", "B PASS"])["verdict"] == "GREEN"
    for nm, args in (("script error", ("SCRIPT ERROR: x\nSMOKE PASS", 0, "SMOKE PASS")), ("no pass line", ("boot ok", 0, "SMOKE PASS")),
                     ("one of two pass lines", ("A PASS", 0, ["A PASS", "B PASS"])), ("empty log", ("", 0, None)), ("bad exit", ("boot", 139, None))):
        assert smoke_verdict(*args)["verdict"] == "RED", nm
        print("red as meant: smoke", nm)
    assert perf_verdict([5.0, 5.1, 5.0], [5.1, 5.2, 5.1], 0.05)["verdict"] == "GREEN"
    assert perf_verdict([10.0, 10.1, 10.0], [10.2, 10.1, 10.3], 0.05)["verdict"] == "GREEN", "drifted hold must still pass"
    assert perf_verdict([5.0, 5.1, 5.0], [5.4, 5.5, 5.6], 0.05)["verdict"] == "RED"
    print("red as meant: perf +10 %")
    assert perf_verdict([5.0], [5.0, 5.1], 0.05)["verdict"] == "INCOMPLETE"
    print("red as meant: perf too few runs")
    assert busy_check(["codex"], [sys.executable, "-c", "print('Codex.exe')"]).startswith("running")
    print("red as meant: busy PC")
    b.save_stage("smoke", {"verdict": "RED"})
    b.m["smoke"] = {}
    b.report()
    assert json.load(open(b.result_path))["play_line"].startswith("NOT ready")
    b.save_stage("smoke", {"verdict": "GREEN"})
    b.report()
    assert json.load(open(b.result_path))["play_line"].startswith("Costa, play THIS one")
    shutil.rmtree(t, ignore_errors=True)
    print("SELFTEST GREEN")


def main():
    if len(sys.argv) == 2 and sys.argv[1] == "selftest":
        return selftest()
    if len(sys.argv) != 3:
        print(__doc__)
        sys.exit(2)
    b = Build(sys.argv[1])
    stage = sys.argv[2]
    try:
        if stage == "all":
            b.plan()
            b.cut()
            b.firewall()
            for s in ("smoke", "perf"):
                if s in b.m:
                    getattr(b, s)()
            b.report()
        else:
            getattr(b, stage)()
    except Red as e:
        print("RED:", e)
        if stage == "all" and os.path.isdir(b.out):
            b.report()
        sys.exit(1)


if __name__ == "__main__":
    main()
