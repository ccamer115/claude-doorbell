#!/usr/bin/env python3
"""CRV17C G2 gauge (TESTEXIT) and fixer. Fiction: a video game.
Gauge:  python3 -I tests/v70testexit/lint_exit.py tests   -> "TESTEXIT PASS 0 left" (exit 0) or "TESTEXIT FAIL n left" + the rows (exit 1).
Fixer:  python3 -I tests/v70testexit/lint_exit.py --fix tests
Red: run the gauge on a tree without the G2 fixes (51 rows left on 8d973774).
G2 helper: find SceneTree tests whose last verdict line is `"PASS" if COND else "FAIL"` and whose next quit is an unconditional quit(0)/quit().
--fix rewrites that quit to quit(0 if (COND) else 1). Prints one row per file: FIXABLE/FIXED/MANUAL."""
import re, sys, glob
fix = "--fix" in sys.argv
roots = [a for a in sys.argv[1:] if not a.startswith("--")]
VERD = re.compile(r'"PASS"\s+if\s+(.+?)\s+else\s+"FAIL"')
QUIT = re.compile(r'^(\s*)quit\((0?)\)\s*$')
out = []
for root in roots:
    for p in sorted(glob.glob(root + "/**/*.gd", recursive=True)):
        lines = open(p, encoding="utf-8", errors="replace").read().split("\n")
        if not any("extends SceneTree" in l for l in lines[:40]):
            continue
        changed = False
        for i, l in enumerate(lines):
            m = QUIT.match(l)
            if not m:
                continue
            # look back up to 6 lines, same function body, for a verdict ternary
            cond = None
            for j in range(i - 1, max(-1, i - 7), -1):
                if re.match(r'^\s*(func|static func)\b', lines[j]):
                    break
                v = VERD.search(lines[j])
                if v and "print" in lines[j] and re.match(r'^(\s*)', lines[j]).group(1) == m.group(1):   # the verdict print at the quit's own indent (same block)
                    cond = v.group(1)
                    break
            if cond is None:
                continue
            ind = m.group(1)
            # the quit must be at the verdict print's indent (not inside an early-return branch)
            out.append((p, i + 1, cond))
            if fix:
                lines[i] = "%squit(0 if (%s) else 1)   # CRV17C G2: a FAIL verdict exits 1 (was quit(%s): FAIL printed, exit 0)" % (ind, cond, m.group(2))
                changed = True
        if changed:
            open(p, "w", encoding="utf-8", newline="").write("\n".join(lines))
for p, ln, c in out:
    print(("FIXED" if fix else "LEFT") + "\t%s:%d\t%s" % (p, ln, c))
if fix:
    print("TESTEXIT FIXED %d" % len(out))
else:
    print("TESTEXIT %s %d left (a SceneTree test that prints a PASS/FAIL verdict and then quits 0 unconditionally)" % ("PASS" if not out else "FAIL", len(out)))
    sys.exit(0 if not out else 1)
