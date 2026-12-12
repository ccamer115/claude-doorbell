"""reach_build.py: one tool for the Project Reach build loop on the PC (5 Dec 2026). Fiction: a video game.

  python -I reach_build.py <manifest.json> plan            dry run: sha checks + every bat's changed lines, nothing copied
  python -I reach_build.py <manifest.json> cut             build the folder (hard links, bats, pck copy + overlay)
  python -I reach_build.py <manifest.json> firewall        kick the firewall allow task (warning only)
  python -I reach_build.py <manifest.json> smoke           headless launch check per bat, drop-in cleared, 0 script errors
  python -I reach_build.py <manifest.json> perf            perf gate: control, build, control in one exclusive hold on a quiet PC
  python -I reach_build.py <manifest.json> perfplan        write the perf hold script (perf_hold.sh) and print it, run nothing
  python -I reach_build.py <manifest.json> rules           rule checks on the cut folder (rule_checks.py): native libs, runner watchdogs,
                                                         boot settings/switch count only go down; plus the native load probe if smoke is set
  python -I reach_build.py <manifest.json> report          README + the "play THIS one" line from BUILD_RESULT.json
  python -I reach_build.py <manifest.json> all             plan, cut, firewall, rules, smoke, perf, report; stops at the first red
  python -I reach_build.py selftest                        every gate fails once on purpose (no game needed)

Results of every stage land in <out folder>/BUILD_RESULT.json (the tracker update reads that file).
Manifest keys: see example_manifest.json. "existing_build": true = perf-only on a build already cut: plan/cut skipped, out_build
used as is, results and logs in tools/buildloop/runs/<name>/. perf "cand_runner_args": extra runner args for the candidate arms only. Paths may be absolute or relative to "root".
"""
import datetime, hashlib, json, os, re, shutil, statistics, subprocess, sys, tempfile

HERE = os.path.dirname(os.path.abspath(__file__))
SET_RE = re.compile(r'^(\s*set\s+")([A-Za-z0-9_]+)=([^"]*)(".*)$', re.I)
DEFAULT_SMOKE_ENV = {"REACH_DROPIN_V67": "off", "REACH_BASEDROP_V67": "off", "REACH_NOGRAB": "1"}


NATIVE_EXT = (".dll", ".so", ".dylib")
# A GDExtension that does not load leaves the game on its slow GDScript fallback with no script error (V69: reach_ai + reach_sight).
NATIVE_FAIL_RE = r"Can't open (?:GDExtension )?dynamic library|Error loading extension|GDExtension dynamic library not found"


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
        self.out = self.p(self.m["out_build"])
        # "existing_build": true = a build that is already cut (perf-only path): plan/cut are skipped, out_build is used as is,
        # and nothing is written inside it: results and logs go to tools/buildloop/runs/<name>/ (or "state_dir")
        self.existing = bool(self.m.get("existing_build"))
        self.base = self.out if self.existing else self.p(self.m["base_build"])
        self.bats = self.m.get("bats") or sorted(n for n in os.listdir(self.base) if n.lower().endswith(".bat"))
        self.pck = self.m.get("pck", "ProjectReach.pck")
        self.exe = self.m.get("exe", "ProjectReach.exe")
        if self.existing:
            self.state_dir = self.p(self.m.get("state_dir", os.path.join(HERE, "runs", self.m["name"])))
            self.logs = self.state_dir
        else:
            self.state_dir = self.out
            self.logs = os.path.join(self.out, "_logs")
        self.result_path = os.path.join(self.state_dir, "BUILD_RESULT.json")

    def p(self, x):
        return x if os.path.isabs(x) else os.path.join(self.root, x)

    # ---------- result file
    def load_result(self):
        if os.path.exists(self.result_path):
            return json.load(open(self.result_path, encoding="utf-8"))
        return {"name": self.m["name"], "out": self.out, "base": self.base, "stages": {}}

    def save_stage(self, stage, data):
        if self.existing:
            os.makedirs(self.state_dir, exist_ok=True)
        if not os.path.isdir(self.state_dir):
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
        if self.existing:
            if not quiet:
                print("PLAN skipped: existing_build (using %s as is)" % self.out)
            return {}, [], {}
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
        if self.existing:
            if not os.path.isfile(os.path.join(self.out, self.exe)):
                raise Red("existing build has no %s: %s" % (self.exe, self.out))
            self.save_stage("cut", {"verdict": "GREEN", "why": "existing build, not cut", "bats": self.bats, "bat_changes": {},
                                    "pck_bytes": os.path.getsize(os.path.join(self.out, self.pck))})
            print("CUT skipped: existing_build", self.out)
            return
        files, notes, texts = self.plan(quiet=True)
        # crash fixes 12 Dec 2026: native libraries go beside the exe, never into the pck (Godot finds res://bin/x.dll inside the pck,
        # so it does not fall back to the exe folder, and Windows cannot load a DLL from inside a pck: Error 126)
        natives = {rel: v for rel, v in files.items() if rel.lower().endswith(NATIVE_EXT)}
        for rel in natives:
            del files[rel]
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
        for rel, (full, _, _) in sorted(natives.items()):
            d = os.path.join(self.out, os.path.basename(rel))
            if os.path.exists(d):
                os.remove(d)   # it is a hard link to the base build: unlink first, never write through it
                if os.path.basename(rel) in linked:
                    linked.remove(os.path.basename(rel))
            shutil.copyfile(full, d)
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
        os.makedirs(ov, exist_ok=True)
        tool = self.p(self.m["patchpck"])   # always run: --drop-native also takes native libraries out of the base pck
        r = subprocess.run([sys.executable, "-I", tool, "--base", outpck, "--out", outpck, "--overlay", ov, "--all", "--drop-native"],
                           capture_output=True, text=True)
        if r.returncode != 0:
            raise Red("patchpck failed rc=%d: %s %s" % (r.returncode, r.stdout[-400:], r.stderr[-400:]))
        dropped = [ln[8:] for ln in r.stdout.splitlines() if ln.startswith("dropped ")]
        if not self.m.get("keep_overlay"):
            shutil.rmtree(ov, ignore_errors=True)
        self.save_stage("cut", {"verdict": "GREEN", "linked": linked, "bats": self.bats, "notes": notes,
                                "natives_beside_exe": {os.path.basename(rel): h[:16] for rel, (_, h, _) in sorted(natives.items())},
                                "pck_dropped_natives": dropped,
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

    def rules(self):
        """Written build rules as checks (12 Dec 2026, rule_checks.py beside this file). Manifest "rules" (optional):
        {"watchdog_dirs": [...], "tree": <source tree for the switch count>, "native_probe": true}."""
        sys.path.insert(0, HERE)
        import rule_checks
        g = self.m.get("rules", {})
        rows, red = [], False
        checks = [("native", lambda: rule_checks.check_native(self.out)),
                  ("watchdog", lambda: rule_checks.check_watchdog([HERE] + [self.p(x) for x in g.get("watchdog_dirs", [])])),
                  ("boot", lambda: rule_checks.check_boot(self.out, prev=None if self.existing else self.base,
                                                          tree=self.p(g["tree"]) if g.get("tree") else None))]
        for name, fn in checks:
            ok = fn()
            rows.append({"check": name, "verdict": "GREEN" if ok else "RED"})
            red = red or not ok
        if g.get("native_probe", True) and "smoke" in self.m:
            os.makedirs(self.logs, exist_ok=True)
            log = os.path.join(self.logs, "rules_native_probe.txt")
            rc, text = self.run_game("shared", "rules_native_probe", self.out, dict(DEFAULT_SMOKE_ENV),
                                     ["--headless", "--script", "res://tests/rules/native_probe.gd"], log, 120)
            ok = "NATIVE-PROBE PASS" in text and not re.search(NATIVE_FAIL_RE, text)
            print("RULES native probe", "GREEN" if ok else "RED", (re.findall(r"NATIVE-PROBE.*|NATIVE-NOT-LOADED.*", text) or ["no probe line (is tests/rules/native_probe.gd in the pck?)"])[-1])
            rows.append({"check": "native_probe", "verdict": "GREEN" if ok else "RED", "rc": rc})
            red = red or not ok
        self.save_stage("rules", {"verdict": "RED" if red else "GREEN", "checks": rows})
        if red:
            raise Red("rule checks red: " + ", ".join(r["check"] for r in rows if r["verdict"] == "RED"))

    def smoke(self):
        s = self.m["smoke"]
        logs = self.logs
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

    def perf(self, render_only=False):
        """Perf gate = the PC queue's PLAY walk: control, candidate(s), control in ONE exclusive hold, after the PC is quiet.
        render_only (stage perfplan): write perf_hold.sh, print it, run nothing."""
        g = self.m["perf"]
        logs = self.logs
        if render_only and not self.existing and not os.path.isdir(self.out):
            logs = os.path.join(HERE, "runs", self.m["name"])   # not cut yet: never create the out folder (cut would go red)
        os.makedirs(logs, exist_ok=True)
        ctl = self.p(g["control_build"])
        bat = g.get("bat", "PLAY.bat")
        arms = [("ctl1", ctl)] + [("cand%d" % i, self.out) for i in range(1, g.get("reps", 1) + 1)] + [("ctl2", ctl)]
        runner = fwd(self.p(g["runner"]))
        q = g.get("quiet", {})
        sh = ["#!/usr/bin/env bash", "# written by reach_build.py perf (%s): one exclusive hold for every arm; Fiction: a video game" % self.m["name"],
              "R=%s" % sq(fwd(self.root)), "L=%s" % sq(fwd(logs)),
              "quiet() { powershell -NoProfile -ExecutionPolicy Bypass -File %s -Cpu %d -Gpu %d -Idle %d -Procs %s | tr -d '\\r'; }"
              % (sq(fwd(os.path.join(HERE, "quiet.ps1"))), q.get("cpu_pct", 12), q.get("gpu_pct", 10), q.get("idle_s", 600),
                 sq(q.get("procs", "blender|ffmpeg|ProjectReach|godot"))),
              "waitq() { local end=$((SECONDS+%d)); while [ $SECONDS -lt $end ]; do" % q.get("max_wait_s", 1800),
              '  a=$(quiet); if [ "${a%% *}" = QUIET ]; then sleep 20; b=$(quiet); [ "${b%% *}" = QUIET ] && { echo "$1 $b"; return 0; }; a=$b; fi',
              '  echo "waiting: $a"; sleep 60; done; echo "CONTENDED $a"; return 1; }',
              "waitq pre-lock || exit 8", "export GODOT_LOCK_OWNER_PID=$$",
              'bash "$R/godot_lock.sh" take exclusive perfgate >/dev/null 2>&1 || { echo "lock refused"; exit 9; }',
              'waitq in-lock || { bash "$R/godot_lock.sh" free perfgate >/dev/null 2>&1; exit 8; }',
              "export PCWALK_EXTRA=%s" % sq(g.get("extra_game_args", "--screen 1")),
              'cd "$L" || exit 7   # an empty folder: the runner looks for probe files in its cwd first']
        for name, folder in arms:
            od = fwd(os.path.join(logs, "gate_%s" % name))
            cmd = ["python", "-I", runner, "--exe", fwd(os.path.join(folder, self.exe)), "--play-bat", fwd(os.path.join(folder, bat)),
                   "--probe-root", fwd(self.p(g["probe_root"])), "--arms", "base", "--out", od] + \
                  [str(x).replace("{root}", fwd(self.root)) for x in g.get("runner_args", []) +
                   (g.get("cand_runner_args", []) if name.startswith("cand") else [])]
            sh.append("rm -rf %s" % sq(od))
            sh.append(" ".join(sq(c) for c in cmd) + ' > "$L/perf_%s.txt" 2>&1; echo "arm %s rc=$? $(date +%%H:%%M)"' % (name, name))
            sh.append("rm -rf %s" % sq(od + "/appdata"))
        sh.append('echo "post $(quiet)"')
        sh.append('bash "$R/godot_lock.sh" free perfgate >/dev/null 2>&1')
        hold = os.path.join(logs, "perf_hold.sh")
        open(hold, "w", encoding="utf-8", newline="\n").write("\n".join(sh) + "\n")
        if render_only:
            print(open(hold, encoding="utf-8").read())
            print("PERFPLAN: wrote %s (nothing run)" % hold)
            return hold
        r = subprocess.run([self.m.get("bash", "bash"), hold], capture_output=True, text=True)
        print(r.stdout[-1500:])
        if r.returncode == 8:
            self.save_stage("perf", {"verdict": "CONTENDED", "why": r.stdout.strip().splitlines()[-1][:200]})
            raise Red("PC never went quiet, perf gate not run")
        if r.returncode == 9:
            self.save_stage("perf", {"verdict": "INCOMPLETE", "why": "exclusive lock refused"})
            raise Red("exclusive lock refused")
        runs = {}
        for name, _ in arms:
            # the WALK-SUMMARY line is in the arm log the runner writes under --out (the exe's own log folded in), not on stdout
            f = os.path.join(logs, "gate_%s" % name, "00_base.log")
            runs[name] = walk_metric(open(f, encoding="utf-8", errors="replace").read() if os.path.exists(f) else "",
                                     g.get("metric_regex", METRIC_RE), g.get("frames_regex", FRAMES_RE), g.get("min_frames", 1000))
            print("PERF %s %s" % (name, runs[name]))
        v = perf_verdict([runs[n]["ms"] for n, _ in arms if n.startswith("ctl") and runs[n]["ok"]],
                         [runs[n]["ms"] for n, _ in arms if n.startswith("cand") and runs[n]["ok"]], g.get("tolerance", 0.05),
                         min_ctl=2, min_build=1)
        v.update({"runs": runs, "metric": "PLAY walk median frame ms, ultrawide", "control": os.path.basename(ctl.rstrip("/\\"))})
        ref = g.get("reference_ms")
        if ref and v.get("control_median") and abs(v["control_median"] / ref - 1) > g.get("drift_note_pct", 10) / 100.0:
            v["drift_note"] = "control read %.2f ms vs stored %.2f: the PC itself is off today (verdict still uses the same-hold control)" \
                % (v["control_median"], ref)
        self.save_stage("perf", v)
        if g.get("gate_log"):
            gl = self.p(g["gate_log"])
            os.makedirs(os.path.dirname(gl), exist_ok=True)
            with open(gl, "a", encoding="utf-8") as f:
                f.write("- %s %s: %s %s %s\n" % (datetime.datetime.now().strftime("%Y-%m-%d %H:%M"), self.m["name"], v["verdict"],
                                                v["why"], v.get("drift_note", "")))
        print("PERF %s: %s %s" % (v["verdict"], v["why"], v.get("drift_note", "")))
        if v["verdict"] != "GREEN":
            raise Red("perf gate " + v["verdict"])

    def perfplan(self):
        return self.perf(render_only=True)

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
        open(os.path.join(self.state_dir, "README_%s.txt" % self.m["name"]), "w", encoding="utf-8").write("\n".join(lines))
        need = [k for k in ("cut", "smoke", "perf") if k in self.m or k == "cut"]
        green = all(st.get(k, {}).get("verdict") == "GREEN" for k in need)
        r["play_line"] = ("Costa, play THIS one: %s" % os.path.join(self.out, self.m.get("play_bat", "PLAY.bat"))) if green else \
            "NOT ready to play: " + ", ".join("%s %s" % (k, st.get(k, {}).get("verdict", "not run")) for k in need)
        json.dump(r, open(self.result_path, "w", encoding="utf-8"), indent=1)
        print(r["play_line"])


def smoke_verdict(log, rc, pass_regex=None):
    errs = len(re.findall(r"SCRIPT ERROR|Parse Error", log))
    row = {"rc": rc, "script_errors": errs, "verdict": "GREEN"}
    native = re.findall(r"(?:" + NATIVE_FAIL_RE + r").*", log)
    if errs:
        row.update(verdict="RED", why="%d script/parse error(s)" % errs)
    elif native:
        row.update(verdict="RED", why="native library did not load: %s" % native[0][:160])
    elif pass_regex and [x for x in ([pass_regex] if isinstance(pass_regex, str) else pass_regex) if not re.search(x, log)]:
        row.update(verdict="RED", why="pass line not found: %s"
                   % [x for x in ([pass_regex] if isinstance(pass_regex, str) else pass_regex) if not re.search(x, log)][0])
    elif not log.strip():
        row.update(verdict="RED", why="empty log (game did not start)")
    elif rc not in (0,) and not pass_regex:
        row.update(verdict="RED", why="exit code %s" % rc)
    return row


METRIC_RE = r"median frame ([\d.]+) ms"
FRAMES_RE = r"\| frames (\d+) \|"   # WALK-SUMMARY "| frames 9126 |" (not the "0 frames over 1000" draws count)


def fwd(p):
    return p.replace("\\", "/")


def sq(x):
    return "'" + str(x).replace("'", "'\\''") + "'"


def walk_metric(text, metric_regex=METRIC_RE, frames_regex=FRAMES_RE, min_frames=1000):
    lines = [l for l in text.splitlines() if l.startswith("WALK-SUMMARY")]
    if not lines:
        return {"ok": False, "why": "no WALK-SUMMARY line"}
    m1, m2 = re.search(metric_regex, lines[-1]), re.search(frames_regex, lines[-1])
    if not m1:
        return {"ok": False, "why": "no median frame in the WALK-SUMMARY line"}
    ms = float(m1.group(1))
    if not m2:
        return {"ok": False, "ms": ms, "why": "no frames count in the WALK-SUMMARY line"}
    fr = int(m2.group(1))
    if fr <= min_frames:
        return {"ok": False, "ms": ms, "frames": fr, "why": "only %d frames (need more than %d)" % (fr, min_frames)}
    return {"ok": True, "ms": ms, "frames": fr}


def perf_verdict(control, build, tol, min_ctl=2, min_build=2):
    if len(control) < min_ctl or len(build) < min_build:
        return {"verdict": "INCOMPLETE", "why": "need %d control and %d candidate arms that count, got %d and %d"
                % (min_ctl, min_build, len(control), len(build))}
    c, b = statistics.mean(control), statistics.median(build)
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
    sys.path.insert(0, HERE)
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
    # crash fixes 12 Dec 2026: an overlay native library lands beside the exe (unlinked from the base), never in the overlay/pck
    os.makedirs(os.path.join(t, "p3", "bin"))
    open(os.path.join(t, "p3", "bin", "x.dll"), "wb").write(b"newdll")
    b3 = mk(out_build="Test Builds/OUT3", overlays=[{"path": "p1"}, {"path": "p3"}], keep_overlay=True)
    b3.cut()
    assert open(os.path.join(b3.out, "x.dll"), "rb").read() == b"newdll", "overlay dll not beside the exe"
    assert open(os.path.join(base, "x.dll"), "rb").read() == b"dll", "base dll written through the hard link"
    assert not os.path.exists(os.path.join(b3.out, "_overlay", "bin", "x.dll")), "dll went into the pck overlay"
    print("native routing: beside the exe, base untouched")
    # real patchpck on a tiny v3 pck: --drop-native removes bin/*.dll entries, keeps the rest
    import struct as _st
    tp = os.path.join(t, "tiny.pck")
    def _mk_pck(entries):
        body = b"".join(d for _, d in entries)
        hdr = b"GDPC" + _st.pack("<4I", 3, 4, 7, 2) + _st.pack("<IQQ", 0, 0, 0) + b"\0" * 64
        off = len(hdr); recs = []
        for pth, d in entries:
            recs.append((pth, off, len(d))); off += len(d)
        dir_off = off
        out = bytearray(hdr + body)
        out += _st.pack("<I", len(recs))
        for pth, o, n in recs:
            pb = pth.encode(); pb += b"\0" * ((-len(pb)) % 4)
            out += _st.pack("<I", len(pb)) + pb + _st.pack("<QQ", o, n) + hashlib.md5(b"").digest() + _st.pack("<I", 0)
        out[4 + 16 + 4 + 8:4 + 16 + 4 + 16] = _st.pack("<Q", dir_off)
        open(tp, "wb").write(bytes(out))
    _mk_pck([("res://bin/reach_ai.windows.template_debug.x86_64.dll", b"MZ"), ("res://fps/a.gd", b"x")])
    real = os.path.join(HERE, "patchpck.py")
    r = subprocess.run([sys.executable, "-I", real, "--base", tp, "--out", tp, "--overlay", os.path.join(t, "p3"), "--all", "--drop-native"],
                       capture_output=True, text=True)
    assert r.returncode == 0, r.stderr
    sys.path.insert(0, HERE)
    import patchpck as _pp
    with open(tp, "rb") as f:
        _, ents, _ = _pp.read_dir(f)
    assert "res://fps/a.gd" in ents and not [k for k in ents if k.endswith(".dll")], ents
    print("patchpck --drop-native: dll entries gone, others kept")
    assert smoke_verdict("boot ok\nSMOKE PASS", 0, "SMOKE PASS")["verdict"] == "GREEN"
    assert smoke_verdict("A PASS\nB PASS", 0, ["A PASS", "B PASS"])["verdict"] == "GREEN"
    for nm, args in (("script error", ("SCRIPT ERROR: x\nSMOKE PASS", 0, "SMOKE PASS")), ("no pass line", ("boot ok", 0, "SMOKE PASS")),
                     ("one of two pass lines", ("A PASS", 0, ["A PASS", "B PASS"])), ("empty log", ("", 0, None)), ("bad exit", ("boot", 139, None)),
                     ("native library missing", ("ERROR: Can't open dynamic library: bin/reach_ai.windows.template_debug.x86_64.dll. Error: Error 126\nSMOKE PASS", 0, "SMOKE PASS")),
                     ("extension not loaded", ("ERROR: Error loading extension: 'res://bin/reach_sight.gdextension'.\nSMOKE PASS", 0, "SMOKE PASS"))):
        assert smoke_verdict(*args)["verdict"] == "RED", nm
        print("red as meant: smoke", nm)
    assert perf_verdict([5.0, 5.1, 5.0], [5.1, 5.2, 5.1], 0.05)["verdict"] == "GREEN"
    assert perf_verdict([10.0, 10.1, 10.0], [10.2, 10.1, 10.3], 0.05)["verdict"] == "GREEN", "drifted hold must still pass"
    assert perf_verdict([5.0, 5.1, 5.0], [5.4, 5.5, 5.6], 0.05)["verdict"] == "RED"
    print("red as meant: perf +10 %")
    assert perf_verdict([5.0], [5.0, 5.1], 0.05)["verdict"] == "INCOMPLETE"
    real = ("WALK-SUMMARY env '' control '' | frames 9126 | median frame 5.00 ms (200 fps) | p95 9.8 ms | p99 10.5 ms | worst 31 ms "
            "(min fps 33) | draws median 523 max 844, 0 frames over 1000 | hitches >= 50 ms: 0 []")
    assert walk_metric("PCWALK arm 1/1 base ...\n" + real + "\n" + real) == {"ok": True, "ms": 5.0, "frames": 9126}
    assert not walk_metric(real.replace("frames 9126", "frames 640"))["ok"]
    assert not walk_metric(real.replace("| frames 9126 ", ""))["ok"], "the draws count '0 frames over' must not stand in for frames"
    assert not walk_metric("PCWALK_SUMMARY row x, 60 s walk, 1 arms; base median frame 5.00 ms (200 fps)\nbase  5.00 200")["ok"], \
        "the runner's stdout table is not a WALK-SUMMARY line"
    assert not walk_metric("crashed")["ok"]
    print("red as meant: perf arm with too few frames / no summary line")
    print("red as meant: perf too few runs")
    assert busy_check(["codex"], [sys.executable, "-c", "print('Codex.exe')"]).startswith("running")
    print("red as meant: busy PC")
    # perf-only path on an existing build: plan/cut skipped, nothing written in the build, hold script renders and parses
    eb = os.path.join(t, "Test Builds", "EXIST ING")
    shutil.copytree(base, eb)
    me = {"name": "SELFX", "root": t, "out_build": "Test Builds/EXIST ING", "existing_build": True, "state_dir": os.path.join(t, "runs x"),
          "perf": {"control_build": "Test Builds/BASE", "runner": "w/tools/pcwalk_runner.py", "probe_root": "w/source",
                   "runner_args": ["--cold", "--env", "WALK_SENT=0"], "extra_game_args": "--screen 1"}}
    pe = os.path.join(t, "me.json")
    json.dump(me, open(pe, "w"))
    x = Build(pe)
    before = sorted(os.listdir(eb))
    assert x.plan(True) == ({}, [], {})
    x.cut()
    hold = x.perfplan()
    assert sorted(os.listdir(eb)) == before, "existing build folder written"
    ht = open(hold, encoding="utf-8").read()
    order = [ht.index("gate_%s'" % n) for n in ("ctl1", "cand1", "ctl2")]
    assert order == sorted(order) and ht.count("take exclusive") == 1 and "PCWALK_EXTRA='--screen 1'" in ht, ht
    assert "'%s/Test Builds/EXIST ING/ProjectReach.exe'" % fwd(t) in ht and "\\" not in ht.replace("\\r", ""), "paths not quoted forward"
    rn = subprocess.run([x.m.get("bash", "bash"), "-n", hold], capture_output=True, text=True)
    assert rn.returncode == 0, rn.stderr
    assert not os.path.exists(os.path.join(t, "runs x", "gate_ctl1")), "perfplan ran something"
    nb = mk(name="SELFN", out_build="Test Builds/NOTCUT", perf=me["perf"])
    nb.perfplan()
    assert not os.path.exists(nb.out), "perfplan before cut created the out folder"
    shutil.rmtree(os.path.join(HERE, "runs", "SELFN"), ignore_errors=True)
    print("red as meant: perfplan before cut leaves the out folder alone")
    print("perf-only path: plan/cut skipped, hold script ctl1/cand1/ctl2 in one hold, bash -n OK")
    b.save_stage("smoke", {"verdict": "RED"})
    b.m["smoke"] = {}
    b.report()
    assert json.load(open(b.result_path))["play_line"].startswith("NOT ready")
    b.save_stage("smoke", {"verdict": "GREEN"})
    b.report()
    assert json.load(open(b.result_path))["play_line"].startswith("Costa, play THIS one")
    shutil.rmtree(t, ignore_errors=True)
    import rule_checks
    assert rule_checks.selftest(), "rule_checks selftest red"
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
            b.rules()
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
