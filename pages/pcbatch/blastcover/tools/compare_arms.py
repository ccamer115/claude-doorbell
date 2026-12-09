"""BLASTCOVER_V68 put-back compare (Claude2, 9 Dec 2026). Fiction: a video game.
usage: python -I compare_arms.py <log A> <log B>
Compares the player's damage numbers of every ARM/INFO line of two probe logs (the 'asked' marks and verdict words ignored).
Prints SAME (every blast the same damage) or the lines that differ. Used by row bc57: switch off (bc52) vs hooks taken out (bc57)."""
import sys, re
def arms(p):
    out = {}
    for l in open(p, encoding="utf-8", errors="replace"):
        m = re.match(r"BLASTCOVER68 (ARM|INFO)\s+(\S+)", l)
        if m:
            out[m.group(2)] = re.findall(r"(bomb|shell|grenade|vehicle) (n/a|VOID|[0-9.]+)(?: \(before ([0-9.]+))?", l)
    return out
a, b = arms(sys.argv[1]), arms(sys.argv[2])
if not a or not b:
    print("COMPARE VOID: no ARM lines in %s" % (sys.argv[1] if not a else sys.argv[2])); sys.exit(2)
diff = [k for k in sorted(set(a) | set(b)) if [x[:2] for x in a.get(k, [])] != [x[:2] for x in b.get(k, [])]]
for k in diff:
    print("DIFFERS %s: %s | %s" % (k, a.get(k), b.get(k)))
print("COMPARE %s: %d arms, %d differ" % ("SAME" if not diff else "DIFFERENT", len(set(a) | set(b)), len(diff)))
sys.exit(0 if not diff else 1)
