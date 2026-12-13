"""I1 CUT_NOTES generator (13 Dec 2026, cloud). Fiction: a video game.
Reads every CRV17 / CRV17B / CRV17C patch (*.diff, *.patch) and README, plus the Sunday LAN PLAY_SAFE.bat, and writes one table of switches.
Usage: python3 -I cut_notes.py <project-files root> <PLAY_SAFE.bat> <out.md> <out.csv>
Switch = a flag in a data/v70/*.json the patch adds or changes. Env = REACH_<FLAG upper> unless the patch's code names another REACH_* for it."""
import csv, json, os, re, sys

ROOT, SAFE, OUT_MD, OUT_CSV = sys.argv[1:5]
safe_lines = {}
for ln in open(SAFE, encoding="utf-8", errors="replace"):
    m = re.match(r'^\s*set\s+"(REACH_[A-Za-z0-9_]+)=([^"]*)"', ln, re.I)
    if m:
        safe_lines[m.group(1).upper()] = m.group(2)
SKIP = {"CRV17B/16/ALL_CRV17_CRV17B_on_8d973774.diff": "combined copy of CRV17 + CRV17B (rows come from the single patches)",
        "CRV17/12/noguns_v70_on_8d973774_plus_items1_2.diff": "item 12 alone; the combined 1+2+12 diff is the one to land",
        "CRV17/2/items1+2_combined_on_8d973774.diff": "superseded by CRV17/12 combined 1+2+12",
        "CRV17/2/aatgt_v70_on_8d973774_plus_item1.diff": "item 2 alone; in CRV17/12 combined",
        "CRV17/1/survremote_v70_on_8d973774.diff": "item 1 alone; in CRV17/12 combined",
        "CRV17B/8/vstate_vsync8_v70_on_8d973774_plus_CRV17_plus_B9.diff": "same file as CRV17B/7",
        "CRV17C/G1/G1_safebrains_v70_on_crv17stack.diff": "DROPPED: superseded by A6 brainsafe_v70 (OVERLAP_A6.md)",
        "CRV17C/E6/NOT_FOR_CUT_own_snapprev_alt.diff": "NOT FOR CUT (its own name)",
        "CRV17C/E1/E1_drivewall_v70_on_ALL_CRV17_CRV17B.diff": "same change as the E1 8d973774 diff, other base"}


def files_of(diff):
    """{path: [added lines]} plus the set of all added text"""
    out, cur = {}, None
    for ln in diff.splitlines():
        if ln.startswith("+++ "):
            cur = ln[4:].strip()
            cur = cur[2:] if cur.startswith("b/") else cur
            out.setdefault(cur, [])
        elif cur and ln.startswith("+") and not ln.startswith("+++"):
            out[cur].append(ln[1:])
    return out


def owed(readme):
    keep = []
    for ln in readme.splitlines():
        if re.search(r"\b(owed|not run|not measured|on the pc|pc rows?|laptop|needs the pc|pc timing)\b", ln, re.I):
            t = re.sub(r"[#*`|]", "", ln).strip()
            if t and len(t) > 8:
                keep.append(t[:160])
    return " / ".join(keep[:2]) if keep else "none listed"


NOT_SWITCH = {"boost_v70": "a craft-row field that boostfx_v70 reads, not a switch",
              "edgecaps_v68": "the existing V68 switch; CRV17/13 rewrites its json with the value unchanged (true)"}
EXTRA_DEFAULT = {"shellair_v70": "ON (data/v70/shellair.json comes from STACK_CHECK/shellair_v70, not from B6/E2)"}
PERF = re.compile(r"\b(ms|fps|frame|perf|draw call|per tick|every tick|_process|_physics_process|raycast|ray|allocation|shader|cpu)\b", re.I)
rows, notes = [], []
for top in ("CRV17", "CRV17B", "CRV17C"):
    base = os.path.join(ROOT, top)
    for item in sorted(os.listdir(base), key=lambda s: (len(s), s)):
        d = os.path.join(base, item)
        if not os.path.isdir(d):
            continue
        readme = ""
        if os.path.exists(os.path.join(d, "README.md")):
            readme = open(os.path.join(d, "README.md"), encoding="utf-8", errors="replace").read()
        pats = sorted(f for f in os.listdir(d) if f.endswith((".diff", ".patch")))
        if not pats:
            notes.append("%s/%s: no patch (%s)" % (top, item, (readme.splitlines() or ["no README"])[0][:120]))
            continue
        for pf in pats:
            key = "%s/%s/%s" % (top, item, pf)
            if key in SKIP:
                notes.append("%s: skipped, %s" % (key, SKIP[key]))
                continue
            fl = files_of(open(os.path.join(d, pf), encoding="utf-8", errors="replace").read())
            added = "\n".join(sum(fl.values(), []))
            envs = set(re.findall(r'REACH_[A-Z0-9_]*_V70\b', added))
            gauges = sorted(p for p in fl if p.startswith("tests/") and p.endswith((".gd", ".py", ".sh")))
            flags = {}
            for p, lines in fl.items():
                if p.startswith("data/") and p.endswith(".json"):
                    try:
                        j = json.loads("\n".join(lines))
                        for k, v in (j.get("flags") or {}).items():
                            if isinstance(v, bool):
                                flags[k] = (p, v)
                    except Exception:
                        pass
                    for m in re.finditer(r'"([a-z0-9_]+_v70)"\s*:\s*(true|false)', "\n".join(lines)):
                        if m.group(1) not in flags:
                            flags[m.group(1)] = (p + " (hunk)", m.group(2) == "true")
            if not flags:
                for e in sorted(envs):
                    flags[e[len("REACH_"):].lower()] = ("env only", None)
            if not flags:
                rows.append({"item": "%s/%s" % (top, item), "patch": pf, "switch": "(no switch: tooling/gauge/doc)", "data": "-", "default": "-", "env_red": "-",
                             "play_safe": "-", "gauge": ", ".join(gauges) or "-", "owed": owed(readme), "perf_risk": "no", "files": len(fl)})
                continue
            for k in [k for k in flags if k in NOT_SWITCH]:
                notes.append("%s: '%s' left out, %s" % (key, k, NOT_SWITCH[k]))
                flags.pop(k)
            for k, (src, val) in sorted(flags.items()):
                env = "REACH_" + k.upper()
                if env not in envs:
                    alt = [e for e in envs if k.upper().replace("_V70", "") in e]
                    env = alt[0] if len(alt) == 1 else env
                ps = safe_lines.get(env)
                rows.append({"item": "%s/%s" % (top, item), "patch": pf, "switch": k, "data": src, "default": {True: "ON", False: "OFF", None: "env"}[val],
                             "env_red": env + "=off", "play_safe": ("set %s=%s" % (env, ps)) if ps is not None else "MISSING (add set \"%s=off\")" % env,
                             "gauge": ", ".join(gauges) or "-", "owed": owed(readme),
                             "perf_risk": "yes" if PERF.search(readme) else "no", "files": len(fl)})

with open(OUT_CSV, "w", newline="", encoding="utf-8") as f:
    w = csv.DictWriter(f, fieldnames=list(rows[0].keys()))
    w.writeheader()
    w.writerows(rows)
cols = ["item", "switch", "default", "env_red", "play_safe", "gauge", "owed", "perf_risk", "patch"]
with open(OUT_MD, "w", encoding="utf-8") as f:
    f.write("# CUT_NOTES: every CRV17 / CRV17B / CRV17C switch (generated by cut_notes.py, %d rows). Fiction: a video game.\n\n" % len(rows))
    f.write("Generated from the patches' added data/v70/*.json flags and REACH_*_V70 names, the items' README.md, and sync to_claude2/sunday_lan/bats/PLAY_SAFE.bat.\n")
    f.write("perf_risk = the README talks about ms / frames / rays / shaders / per-tick work (a keyword heuristic, not a measurement). owed = README lines that say owed / not run / PC / laptop.\n\n")
    f.write("| " + " | ".join(cols) + " |\n|" + "---|" * len(cols) + "\n")
    for r in rows:
        f.write("| " + " | ".join(str(r[c]).replace("|", "/") for c in cols) + " |\n")
    f.write("\n## Patches with no switch row, skipped copies, items with no patch\n")
    for n in notes:
        f.write("- " + n + "\n")
    miss = sorted({r["env_red"][:-4] for r in rows if r["play_safe"].startswith("MISSING")})
    f.write("\n## PLAY_SAFE.bat lines to add (%d)\n```\n" % len(miss))
    for e in miss:
        f.write('set "%s=off"\n' % e)
    f.write("```\n")
print("rows", len(rows), "notes", len(notes))

# ---- one row per switch (the table the PC lands from)
by = {}
for r in rows:
    if r["switch"].startswith("("):
        continue
    b = by.setdefault(r["switch"], {"items": [], "default": "env", "env_red": r["env_red"], "play_safe": r["play_safe"], "gauges": set(), "owed": [], "perf": "no"})
    if r["item"] not in b["items"]:
        b["items"].append(r["item"])
    if r["default"] in ("ON", "OFF"):
        b["default"] = r["default"]
    for g in r["gauge"].split(", "):
        if g and g != "-":
            b["gauges"].add(g)
    if r["owed"] != "none listed" and r["owed"] not in b["owed"]:
        b["owed"].append(r["owed"])
    if r["perf_risk"] == "yes":
        b["perf"] = "yes"
for k, v in EXTRA_DEFAULT.items():
    if k in by:
        by[k]["default"] = v
with open(OUT_MD, "a", encoding="utf-8") as f:
    f.write("\n## ONE ROW PER SWITCH (%d switches): land from this table\n" % len(by))
    f.write("Items = every patch that adds or edits the switch (shared json files list several). Default = the data value in the patches (env = only env-read in that patch).\n\n")
    f.write("| switch | default | env red | PLAY_SAFE.bat | items | gauges | PC/laptop rows owed (README) | perf risk |\n|---|---|---|---|---|---|---|---|\n")
    for k in sorted(by):
        b = by[k]
        f.write("| %s | %s | %s | %s | %s | %s | %s | %s |\n" % (k, b["default"], b["env_red"], b["play_safe"], ", ".join(b["items"]),
                ", ".join(sorted(b["gauges"])) or "-", (" // ".join(b["owed"])[:300] or "none listed").replace("|", "/"), b["perf"]))
print("switches", len(by))
