#!/usr/bin/env python3
"""unsplit.py <tree> <outdir>: rebuild one-file brain.gd / wave.gd / motion.gd from the MON_1 3-part split (base <- middle <- top),
for the PC timing A arm. Base keeps its header + extends; middle and top lose their `extends` line; their bodies follow in chain order.
Fails (exit 1) on a top-level name defined in two parts (the merge would change meaning)."""
import os, re, sys
CHAINS = [("fps/merge02/brain.gd", ["fps/merge02/brain_base.gd", "fps/merge02/brain_act.gd", "fps/merge02/brain.gd"]),
          ("sim/merge02/wave.gd", ["sim/merge02/wave_base.gd", "sim/merge02/wave_flight.gd", "sim/merge02/wave.gd"]),
          ("fps/merge021/motion.gd", ["fps/merge021/motion_base.gd", "fps/merge021/motion_sim.gd", "fps/merge021/motion.gd"])]
TOP = re.compile(r"^(?:static\s+)?(?:func|var|const|signal|enum|class)\s+([A-Za-z_][A-Za-z0-9_]*)")
def main(tree, out):
    bad = 0
    for target, parts in CHAINS:
        seen, chunks = {}, []
        for i, p in enumerate(parts):
            lines = open(os.path.join(tree, p), encoding="utf-8").read().split("\n")
            if i > 0:
                ext = [k for k, l in enumerate(lines) if l.startswith("extends ")]
                want = 'extends "res://%s"' % parts[i - 1]
                if not ext or lines[ext[0]].strip() != want:
                    print("UNSPLIT FAIL %s: first extends is not %s" % (p, want)); bad += 1; continue
                lines = lines[ext[0] + 1:]
            for l in lines:
                m = TOP.match(l)
                if m:
                    if m.group(1) in seen and m.group(1) != "_init":
                        print("UNSPLIT FAIL %s: %s defined in %s and %s" % (target, m.group(1), seen[m.group(1)], p)); bad += 1
                    seen[m.group(1)] = p
            chunks.append("\n## ---- unsplit.py: from %s ----\n" % p + "\n".join(lines) if i else "\n".join(lines))
        dst = os.path.join(out, target); os.makedirs(os.path.dirname(dst), exist_ok=True)
        open(dst, "w", encoding="utf-8", newline="\n").write("\n".join(chunks).rstrip("\n") + "\n")
        print("UNSPLIT %s <- %s (%d top-level names)" % (target, " + ".join(os.path.basename(x) for x in parts), len(seen)))
    print("UNSPLIT RESULT %s" % ("FAIL" if bad else "OK")); return 1 if bad else 0
def selftest():
    """red control: a planted second definition of a top-level name in a middle part must FAIL the merge."""
    import shutil, tempfile
    me = os.path.dirname(os.path.abspath(__file__))
    t = tempfile.mkdtemp()
    try:
        for _, parts in CHAINS:
            for i, p in enumerate(parts):
                d = os.path.join(t, p); os.makedirs(os.path.dirname(d), exist_ok=True)
                head = "extends RefCounted" if i == 0 else 'extends "res://%s"' % parts[i - 1]
                open(d, "w").write(head + "\nfunc f%d() -> int:\n\treturn %d\n" % (i, i))
        green = main(t, os.path.join(t, "out"))
        mid = os.path.join(t, CHAINS[0][1][1]); open(mid, "a").write("func f0() -> int:\n\treturn 9\n")
        red = main(t, os.path.join(t, "out2"))
    finally:
        shutil.rmtree(t, ignore_errors=True)
    ok = green == 0 and red == 1
    print("UNSPLIT SELFTEST %s (clean merge rc %d, planted duplicate rc %d)" % ("PASS" if ok else "FAIL", green, red)); return 0 if ok else 1
if __name__ == "__main__":
    sys.exit(selftest() if sys.argv[1:] == ["selftest"] else main(sys.argv[1], sys.argv[2]))
