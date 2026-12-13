"""reach_build.py: one tool for the Project Reach build loop on the PC (5 Dec 2026). Fiction: a video game.

  python -I reach_build.py <manifest.json> plan            dry run: sha checks + every bat's changed lines, nothing copied
  python -I reach_build.py <manifest.json> cut             build the folder (hard links, bats, pck copy + overlay)
  python -I reach_build.py <manifest.json> firewall        kick the firewall allow task (warning only)
  python -I reach_build.py <manifest.json> smoke           headless launch check per bat, drop-in cleared, 0 script errors
  python -I reach_build.py <manifest.json> perf            perf gate: control, build, control in one exclusive hold on a quiet PC
  python -I reach_build.py <manifest.json> report          README + the "play THIS one" line from BUILD_RESULT.json
  python -I reach_build.py <manifest.json> all             plan, cut, firewall, smoke, perf, report; stops at the first red
  python -I reach_build.py selftest                        every gate fails once on purpose (no game needed)

Results of every stage land in <out folder>/BUILD_RESULT.json (the tracker update reads that file).
Manifest keys: see example_manifest.json. Paths may be absolute or relative to "root".
G3 (CRV17C, stale pck files): "deleted": [paths] and/or "deleted_since": "<commit the base pck was exported from>" with "repo": "<git folder>"
  = source files deleted in git since the base pck. cut drops them (and their .remap/.import/.gdc/.uid companions) from the new pck's directory
  (pckstale.py next to this file); "stale": "check" instead makes any such entry RED. No key: cut says "stale files not checked".
"""
import datetime, hashlib, json, os, re, shutil, statistics, subprocess, sys, tempfile
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import pckstale   # G3 (CRV17C): files deleted in git but still in the patched pck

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
        stale = self.stale_pck(outpck)   # G3 (CRV17C)
        self.save_stage("cut", {"verdict": "GREEN", "linked": linked, "bats": self.bats, "notes": notes, "stale": stale,
                                "pck_bytes": os.path.getsize(outpck),
                                "overlay": {rel: [h[:16], src] for rel, (_, h, src) in sorted(files.items())},
                                "bat_changes": {b: self.bat_text(b)[1] for b in self.bats}})
        print("CUT GREEN:", self.out)

    # ---------- G3 (CRV17C): source files deleted in git since the base pck must not stay in the new pck
    def deleted_paths(self):
        if "deleted" not in self.m and "deleted_since" not in self.m:
            return None
        dels = list(self.m.get("deleted", []))
        if "deleted_since" in self.m:
            repo = self.p(self.m.get("repo", "."))
            r = subprocess.run(["git", "-C", repo, "diff", "--name-only", "--diff-filter=D", self.m["deleted_since"], self.m.get("deleted_until", "HEAD")],
                               capture_output=True, text=True)
            if r.returncode != 0:
                raise Red("git diff for deleted files failed: %s" % r.stderr.strip()[:200])
            dels += [l.strip() for l in r.stdout.splitlines() if l.strip()]
        return dels

    def stale_pck(self, outpck):
        dels = self.deleted_paths()
        if dels is None:
            print("stale files not checked (no \"deleted\" / \"deleted_since\" in the manifest)")
            return {"checked": False}
        if self.m.get("stale", "drop") == "check":
            _, gone = pckstale.stale(outpck, dels)
            if gone:
                raise Red("%d file(s) deleted in git are still in the pck: %s" % (len(gone), ", ".join(gone[:12])))
            return {"checked": True, "deleted_asked": len(dels), "dropped": []}
        _, gone = pckstale.drop(outpck, dels)
        _, left = pckstale.stale(outpck, dels)
        if left:
            raise Red("stale entries left after the drop: %s" % ", ".join(left[:12]))
        print("stale: %d deleted path(s) asked, %d pck entr%s dropped" % (len(dels), len(gone), "y" if len(gone) == 1 else "ies"))
        return {"checked": True, "deleted_asked": len(dels), "dropped": gone}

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
        """Perf gate = the PC queue's PLAY walk: control, candidate(s), control in ONE exclusive hold, after the PC is quiet."""
        g = self.m["perf"]
        logs = os.path.join(self.out, "_logs")
        os.makedirs(logs, exist_ok=True)
        ctl = self.p(g["control_build"])
        bat = g.get("bat", "PLAY.bat")
        arms = [("ctl1", ctl)] + [("cand%d" % i, self.out) for i in range(1, g.get("reps", 1) + 1)] + [("ctl2", ctl)]
        runner = self.p(g["runner"])
        q = g.get("quiet", {})
        sh = ["#!/usr/bin/env bash", "# written by reach_build.py perf: one exclusive hold for every arm",
              'R=$(cygpath -u "%s")' % self.root, 'L=$(cygpath -u "%s")' % logs,
              'quiet() { powershell -NoProfile -ExecutionPolicy Bypass -File "%s" -Cpu %d -Gpu %d -Idle %d -Procs "%s"; }'
              % (os.path.join(HERE, "quiet.ps1"), q.get("cpu_pct", 12), q.get("gpu_pct", 10), q.get("idle_s", 600),
                 q.get("procs", "blender|ffmpeg|ProjectReach|godot")),
              "waitq() { local end=$((SECONDS+%d)); while [ $SECONDS -lt $end ]; do" % q.get("max_wait_s", 1800),
              '  a=$(quiet); if [ "${a%% *}" = QUIET ]; then sleep 20; b=$(quiet); [ "${b%% *}" = QUIET ] && return 0; a=$b; fi',
              '  echo "waiting: $a"; sleep 60; done; echo "CONTENDED $a"; return 1; }',
              "waitq || exit 8", "export GODOT_LOCK_OWNER_PID=$$",
              'bash "$R/godot_lock.sh" take exclusive perfgate >/dev/null 2>&1 || { echo "lock refused"; exit 9; }',
              'waitq || { bash "$R/godot_lock.sh" free perfgate >/dev/null 2>&1; exit 8; }',
              'export PCWALK_EXTRA="%s"' % g.get("extra_game_args", "--screen 1"), 'cd "$(cygpath -u "%s")"' % os.path.dirname(os.path.dirname(runner))]
        for name, folder in arms:
            cmd = ["python", "-I", "tools/" + os.path.basename(runner), "--exe", os.path.join(folder, self.exe), "--play-bat",
                   os.path.join(folder, bat), "--probe-root", self.p(g["probe_root"]), "--arms", "base", "--out",
                   "gate_%s_%s" % (self.m["name"], name)] + [str(x).replace("{root}", self.root) for x in g.get("runner_args", [])]
            sh.append(" ".join('"%s"' % c for c in cmd) + ' > "$L/perf_%s.txt" 2>&1; echo "arm %s rc=$?"' % (name, name))
        sh.append('bash "$R/godot_lock.sh" free perfgate >/dev/null 2>&1')
        hold = os.path.join(logs, "perf_hold.sh")
        open(hold, "w", encoding="utf-8", newline="\n").write("\n".join(sh) + "\n")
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
            f = os.path.join(logs, "perf_%s.txt" % name)
            runs[name] = walk_metric(open(f, encoding="utf-8", errors="replace").read() if os.path.exists(f) else "",
                                     g.get("metric_regex", r"median frame ([\d.]+) ms"), g.get("frames_regex", r"(\d+) frames"),
                                     g.get("min_frames", 1000))
            print("PERF %s %s" % (name, runs[name]))
        v = perf_verdict([runs[n]["ms"] for n, _ in arms if n.startswith("ctl") and runs[n]["ok"]],
                         [runs[n]["ms"] for n, _ in arms if n.startswith("cand") and runs[n]["ok"]], g.get("tolerance", 0.05),
                         min_ctl=2, min_build=1)
        v.update({"runs": runs, "metric": "PLAY walk median frame ms, ultrawide", "control": os.path.basename(ctl)})
        ref = g.get("reference_ms")
        if ref and v.get("control_median") and abs(v["control_median"] / ref - 1) > g.get("drift_note_pct", 10) / 100.0:
            v["drift_note"] = "control read %.2f ms vs stored %.2f: the PC itself is off today (verdict still uses the same-hold control)" \
                % (v["control_median"], ref)
        self.save_stage("perf", v)
        if g.get("gate_log"):
            with open(self.p(g["gate_log"]), "a", encoding="utf-8") as f:
                f.write("- %s %s: %s %s %s\n" % (datetime.datetime.now().strftime("%Y-%m-%d %H:%M"), self.m["name"], v["verdict"],
                                                v["why"], v.get("drift_note", "")))
        print("PERF %s: %s %s" % (v["verdict"], v["why"], v.get("drift_note", "")))
        if v["verdict"] != "GREEN":
            raise Red("perf gate " + v["verdict"])

    def report(self):
        r = self.load_result()
        st = r["stages"]
        lines = ["%s (%s)" % (self.m["name"], os.path.basename(self.out)), "Base: %s" % os.path.basename(self.base), ""]
        for k in ("cut", "firewall", "rules", "smoke", "perf"):
            if k in st:
                lines.append("%-9s %s  %s" % (k, st[k]["verdict"], st[k].get("why", "")))
        if "cut" in st:
            lines += ["", "Bat changes:"] + ["  %s: %s" % (b, "; ".join(c) or "none") for b, c in st["cut"]["bat_changes"].items()]
        lines += ["", self.m.get("notes", "")]
        open(os.path.join(self.out, "README_%s.txt" % self.m["name"]), "w", encoding="utf-8").write("\n".join(lines))
        # A5 (CRV-02 F5, 13 Dec): the rules stage (rule_checks.py, written into BUILD_RESULT.json) counts too. G16 shipped with cut + smoke
        # GREEN while rules said RED (watchdog, boot) because only cut/smoke/perf were read here. Now: rules is needed when the manifest asks
        # for it ("rules" key, as smoke/perf) or a rules stage was recorded, and ANY recorded stage that says RED blocks the play line.
        need = [k for k in ("cut", "rules", "smoke", "perf") if k in self.m or k == "cut" or (k == "rules" and k in st)]
        need += [k for k in st if k not in need and st[k].get("verdict") == "RED"]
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


def walk_metric(text, metric_regex, frames_regex, min_frames):
    lines = [l for l in text.splitlines() if "WALK-SUMMARY" in l] or text.splitlines()
    ms = fr = None
    for l in lines:
        m1 = re.search(metric_regex, l)
        if m1:
            ms = float(m1.group(1))
            m2 = re.search(frames_regex, l)
            fr = int(m2.group(1)) if m2 else None
    if ms is None:
        return {"ok": False, "why": "no median frame line"}
    if fr is not None and fr <= min_frames:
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
    assert walk_metric("WALK-SUMMARY base: median frame 5.21 ms (192 fps) 11520 frames", r"median frame ([\d.]+) ms", r"(\d+) frames", 1000) == {"ok": True, "ms": 5.21, "frames": 11520}
    assert not walk_metric("WALK-SUMMARY base: median frame 5.21 ms (192 fps) 640 frames", r"median frame ([\d.]+) ms", r"(\d+) frames", 1000)["ok"]
    assert not walk_metric("crashed", r"median frame ([\d.]+) ms", r"(\d+) frames", 1000)["ok"]
    print("red as meant: perf arm with too few frames / no summary line")
    print("red as meant: perf too few runs")
    assert busy_check(["codex"], [sys.executable, "-c", "print('Codex.exe')"]).startswith("running")
    print("red as meant: busy PC")
    # G3 (CRV17C): a file deleted in git stays in a binary-patched pck. "stale": "check" is RED on it; the default drops it.
    real = os.path.join(t, "Test Builds", "BASE3")
    os.makedirs(real)
    for nm in ("ProjectReach.exe", "PLAY.bat"):
        shutil.copyfile(os.path.join(base, nm), os.path.join(real, nm))
    pckstale.write_pck(os.path.join(real, "ProjectReach.pck"), {"fps/a.gd": b"one", "fps/old/gone.gd": b"old", "fps/old/gone.gd.uid": b"uid://x",
                                                                "keep.txt": b"hi"})
    noop = os.path.join(t, "nooppatch.py")
    open(noop, "w").write("pass\n")
    expect_red("stale check", lambda: mk(base_build="Test Builds/BASE3", out_build="Test Builds/OUT3a", patchpck=noop, deleted=["fps/old/gone.gd"],
                                         stale="check").cut(), "still in the pck")
    b3 = mk(base_build="Test Builds/BASE3", out_build="Test Builds/OUT3b", patchpck=noop, deleted=["fps/old/gone.gd"])
    b3.cut()
    left = [e["path"] for e in pckstale.read_pck(os.path.join(b3.out, "ProjectReach.pck"))["ents"]]
    assert left == ["fps/a.gd", "keep.txt"], left
    assert json.load(open(b3.result_path))["stages"]["cut"]["stale"]["dropped"] == ["fps/old/gone.gd", "fps/old/gone.gd.uid"]
    assert len(pckstale.read_pck(os.path.join(real, "ProjectReach.pck"))["ents"]) == 4, "base pck touched"
    print("stale drop green: gone.gd + its .uid left the new pck, the base pck kept all 4")
    b.save_stage("smoke", {"verdict": "RED"})
    b.m["smoke"] = {}
    b.report()
    assert json.load(open(b.result_path))["play_line"].startswith("NOT ready")
    b.save_stage("smoke", {"verdict": "GREEN"})
    b.report()
    assert json.load(open(b.result_path))["play_line"].startswith("Costa, play THIS one")
    # A5 (CRV-02 F5): G16 shipped with cut + smoke GREEN and rules RED (watchdog, boot). A RED rules stage must block the play line.
    b.save_stage("rules", {"verdict": "RED", "why": "watchdog, boot"})
    b.report()
    pl = json.load(open(b.result_path))["play_line"]
    if not pl.startswith("NOT ready") or "rules RED" not in pl:
        raise SystemExit("SELFTEST FAIL: rules RED with cut+smoke GREEN still says: " + pl)
    print("red as meant: rules RED blocks the play line |", pl)
    b.save_stage("rules", {"verdict": "GREEN"})
    b.report()
    assert json.load(open(b.result_path))["play_line"].startswith("Costa, play THIS one")
    b.m["rules"] = {}
    st = b.load_result()
    st["stages"].pop("rules")
    json.dump(st, open(b.result_path, "w"), indent=1)
    b.report()
    assert json.load(open(b.result_path))["play_line"].startswith("NOT ready"), "manifest asks for rules, none recorded"
    print("red as meant: manifest needs rules, none run")
    b.save_stage("oddstage", {"verdict": "RED"})
    b.save_stage("rules", {"verdict": "GREEN"})
    b.report()
    assert "oddstage RED" in json.load(open(b.result_path))["play_line"]
    print("red as meant: any other recorded RED stage blocks")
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
