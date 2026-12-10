#!/usr/bin/env python3
"""V68 CRASHFIX patcher (dspark_v68). Fiction: a video game.
  python -I tools/patch_crashfix_v68.py <source_dir> --check    # every anchor must match exactly once
  python -I tools/patch_crashfix_v68.py <source_dir>            # back up (*.crashfix_v68.bak), hook, copy files/
  python -I tools/patch_crashfix_v68.py <source_dir> --revert   # put the backups back, remove copied files
Anchors read from the V68 fold2 tree (Experiments/x_v68fold2_2026-12-07/source, cloud cache 10 Dec). Insert-only edits; all switches OFF in data.
"""
import os, sys, shutil
PKG = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
CF = 'const CrashFixV68 := preload("res://fps/v68/crashfix/crashfix.gd")   # V68 CRASHFIX (dspark_v68): loaded once'
# (file, anchor line start (stripped match: line.startswith after lstrip? no: exact prefix incl. tabs), where, text)
EDITS = [
 ("fps/v66/crash/deadstick.gd", 'const FreeFallV68 := preload("res://fps/v68/freefall/freefall.gd")', "after", CF),
 ("fps/v66/crash/deadstick.gd", '\t\ts.ds_grounded = load("res://fps/v68/engdmg2/engdmg2.gd").grounded_at_disable(c)', "after",
  '\t\ts.ds_grounded = CrashFixV68.grounded(c, bool(s.ds_grounded))   # V68 CRASHFIX (dspark_v68): a craft at rest with its gear within ground_gap_m of the ground counts as on the ground (off: unchanged)'),
 ("fps/v66/crash/deadstick.gd", '\ts.t_disabled = float(s.t_disabled) + dt', "before",
  '\tif CrashFixV68.parked_down(c, s):   # V68 CRASHFIX (dspark_v68): Disabled on the ground = the touchdown now, with no speed (no glide start; off: false)\n\t\treturn true'),
 ("fps/v66/crash/mgr.gd", 'const VehDmg := preload("res://fps/v58/vehdmg_v58.gd")', "after", CF),
 ("fps/v66/crash/mgr.gd", '\t\tlog_rows.append({"ev": "grounded_blew", "craft": String(c.name), "player_was_in": gone_g})', "after",
  '\t\tCrashFixV68.still(c)   # V68 CRASHFIX (dspark_v68): the hull it leaves has no speed (the dead stick\'s glide start put 71 m/s on it; off: nothing)'),
]
NEW = ["fps/v68/crashfix/crashfix.gd", "data/v68/crashfix.json", "tests/v68crashfix/crashfix_gauge.gd"]

def find(text, edit):
    f, anchor, how, new = edit
    if how == "after_exact":
        return text.count(anchor), text.find(anchor)
    lines = text.split("\n")
    hits = [i for i, l in enumerate(lines) if l.startswith(anchor)]
    return len(hits), (hits[0] if hits else -1)

def main():
    if len(sys.argv) < 2: print(__doc__); sys.exit(2)
    src = sys.argv[1]; mode = sys.argv[2] if len(sys.argv) > 2 else "apply"
    files = sorted(set(e[0] for e in EDITS))
    if mode == "--revert":
        for f in files:
            b = os.path.join(src, f) + ".crashfix_v68.bak"
            if os.path.exists(b): shutil.copy2(b, os.path.join(src, f)); os.remove(b); print("reverted", f)
        for f in NEW:
            p = os.path.join(src, f)
            if os.path.exists(p): os.remove(p); print("removed", f)
        print("CRASHFIX revert done"); return
    texts = {f: open(os.path.join(src, f), encoding="utf-8", newline="").read() for f in files}
    errs = []
    for e in EDITS:
        if "CrashFixV68" in texts[e[0]] and "V68 CRASHFIX" in texts[e[0]]:
            errs.append(f"{e[0]}: already patched"); break
        n, _ = find(texts[e[0]], e)
        if n != 1: errs.append(f"{e[0]}: anchor matches {n} times: {e[1][:70]!r}")
    if errs:
        print("CRASHFIX PATCH: NOT applied\n  " + "\n  ".join(errs)); sys.exit(1)
    if mode == "--check":
        print("CRASHFIX PATCH: all %d edits have an anchor that matches once" % len(EDITS)); return
    for e in EDITS:
        f, anchor, how, new = e
        t = texts[f]
        eol = "\r\n" if "\r\n" in t else "\n"
        if how == "after_exact":
            k = t.find(anchor) + len(anchor); t = t[:k] + new.replace("\n", eol) + t[k:]
        else:
            lines = t.split("\n"); _, i = find(t, e)
            cr = "\r" if lines[i].endswith("\r") else ""
            ins = [x + cr for x in new.split("\n")]
            lines[i + 1:i + 1] = ins if how == "after" else []
            if how == "before": lines[i:i] = ins
            t = "\n".join(lines)
        texts[f] = t
    for f in files:
        p = os.path.join(src, f)
        if not os.path.exists(p + ".crashfix_v68.bak"): shutil.copy2(p, p + ".crashfix_v68.bak")
        open(p, "w", encoding="utf-8", newline="").write(texts[f]); print("hooked", f)
    for f in NEW:
        s = os.path.join(PKG, "files", f)
        if os.path.exists(s):
            os.makedirs(os.path.dirname(os.path.join(src, f)), exist_ok=True); shutil.copy2(s, os.path.join(src, f)); print("copied", f)
    print("CRASHFIX patch applied (dspark_v68 OFF in data/v68/crashfix.json)")

main()
