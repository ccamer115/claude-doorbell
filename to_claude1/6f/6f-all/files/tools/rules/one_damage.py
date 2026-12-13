"""R_ONE_DAMAGE (Step 6f-8, rebuild S4; RB-G5 section 5 item 8). One damage call: hit points and shields change only through
fps/combat/damage.gd (Damage.apply / Damage.splash) and the target adapters it names. This check fails when a NEW damage write appears
anywhere else in fps/ (tests are exempt).

Patterns (code only; a '#' comment tail is ignored):
  TAKE    `.take_damage(`           a soldier hit outside the door (the old callers' door Soldier.take_damage -> Damage.soldier_hit)
  VITALS  `vitals.damage(`          the player's hit points outside Damage.player_hit / Damage.apply
  HPW     `hp -=`, `shield -=`, `health -=`, `uplink_hp -=`, `hull_hp -=`   a pool written directly
The calls that existed when 6f-8 landed are the BASELINE (tools/rules/one_damage_baseline.json: per file, per pattern, the count). They all reach
the one call (take_damage is the door) or are listed adapters; a file may only go DOWN. Adapter files (ADAPTERS) may write their own pool.

  python tools/rules/one_damage.py               check (exit 0 PASS / 1 FAIL, one line per new write)
  python tools/rules/one_damage.py --baseline    rewrite the baseline from the tree (only when a migration lowered counts; say so in the commit)
  python tools/rules/one_damage.py --selftest    red control: a planted `x.hp -= 1` in a scratch copy must FAIL, the unchanged copy PASS
Fiction: a video game. Python 3 standard library only.
"""
import json
import os
import re
import shutil
import sys
import tempfile

ROOT = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", ".."))
BASE = os.path.join("tools", "rules", "one_damage_baseline.json")
PATTERNS = {
    "TAKE": re.compile(r"\.take_damage\("),
    "VITALS": re.compile(r"\bvitals\.damage\("),
    "HPW": re.compile(r"\b(hp|shield|health|uplink_hp|hull_hp)\s*-="),
}
# the target adapters fps/combat/damage.gd names (they own their pool's arithmetic)
ADAPTERS = {
    "fps/combat/damage.gd": ("TAKE", "VITALS", "HPW"),
    "fps/merge02/soldier.gd": ("HPW",),               # Soldier._apply_damage_6f
    "fps/systems/vitals.gd": ("HPW",),                # Vitals.damage
    "fps/v58/foefire_v58.gd": ("HPW",),               # FoeFire.hurt_seated / _player_down
    "fps/v69/strike/node.gd": ("HPW",),               # StrikeNode._apply_uplink_6f
    "fps/v67/survival/survend.gd": ("HPW",),          # SurvEnd.hurt (Firebase Command)
    "fps/v64/feel/feel_director.gd": ("HPW",),        # the player's FeelBus shield (kept per path, 6f-2 design call)
}
SKIP_DIRS = ("fps/tests/",)


def _code(line):
    i = line.find("#")
    return line if i < 0 else line[:i]


def scan(root):
    out = {}
    for d, _dirs, files in os.walk(os.path.join(root, "fps")):
        for f in files:
            if not f.endswith(".gd"):
                continue
            p = os.path.join(d, f)
            rel = os.path.relpath(p, root).replace(os.sep, "/")
            if rel.startswith(SKIP_DIRS):
                continue
            with open(p, encoding="utf-8", errors="replace") as fh:
                for n, line in enumerate(fh, 1):
                    c = _code(line)
                    for k, rx in PATTERNS.items():
                        if rx.search(c) and k not in ADAPTERS.get(rel, ()):
                            out.setdefault(rel, {}).setdefault(k, []).append(n)
    return out


def check(root):
    with open(os.path.join(root, BASE), encoding="utf-8") as fh:
        base = json.load(fh)["counts"]
    now = scan(root)
    bad = []
    for rel, kinds in sorted(now.items()):
        for k, lines in sorted(kinds.items()):
            allowed = int(base.get(rel, {}).get(k, 0))
            if len(lines) > allowed:
                bad.append("R_ONE_DAMAGE FAIL %s %s: %d (baseline %d), lines %s: go through Damage.apply / Damage.splash (fps/combat/damage.gd)" % (rel, k, len(lines), allowed, lines))
    for b in bad:
        print(b)
    total = sum(len(v) for kinds in now.values() for v in kinds.values())
    print("R_ONE_DAMAGE %s: %d writes outside the adapters, %d new" % ("PASS" if not bad else "FAIL", total, len(bad)))
    return 0 if not bad else 1


def write_baseline(root):
    now = scan(root)
    doc = {"_doc": "R_ONE_DAMAGE baseline (tools/rules/one_damage.py): per file, per pattern, the count of damage writes that existed when Step 6f-8 landed. Counts may only go down.",
           "counts": {rel: {k: len(v) for k, v in kinds.items()} for rel, kinds in sorted(now.items())}}
    with open(os.path.join(root, BASE), "w", encoding="utf-8", newline="\n") as fh:
        json.dump(doc, fh, indent=1, sort_keys=True)
        fh.write("\n")
    print("R_ONE_DAMAGE baseline written: %d files" % len(doc["counts"]))
    return 0


def selftest(root):
    tmp = tempfile.mkdtemp(prefix="one_damage_")
    try:
        for part in ("fps", os.path.join("tools", "rules")):
            shutil.copytree(os.path.join(root, part), os.path.join(tmp, part), ignore=shutil.ignore_patterns("*.import", "*.uid", "*.glb", "*.png"))
        clean = check(tmp)
        with open(os.path.join(tmp, "fps", "v58", "arms_v58.gd"), "a", encoding="utf-8") as fh:
            fh.write("\nfunc _r_one_damage_red(x) -> void:\n\tx.hp -= 1.0\n")
        planted = check(tmp)
    finally:
        shutil.rmtree(tmp, ignore_errors=True)
    ok = clean == 0 and planted == 1
    print("R_ONE_DAMAGE SELFTEST %s: unchanged copy %s, planted `x.hp -= 1.0` %s" % ("PASS" if ok else "FAIL", "PASS" if clean == 0 else "FAIL", "FAIL (as it must)" if planted == 1 else "PASS (wrong)"))
    return 0 if ok else 1


if __name__ == "__main__":
    a = sys.argv[1:]
    if "--baseline" in a:
        sys.exit(write_baseline(ROOT))
    if "--selftest" in a:
        sys.exit(selftest(ROOT))
    sys.exit(check(ROOT))
