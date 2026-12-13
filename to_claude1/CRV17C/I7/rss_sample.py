"""CRV17C I7: peak RSS of the godot children of the given pids, sampled every 2 s until killed. Writes <out> each sample. Fiction: a video game."""
import os, sys, time
out = sys.argv[1]; roots = [int(p) for p in sys.argv[2:]]
names = {roots[0]: "host", roots[1]: "join"} if len(roots) > 1 else {roots[0]: "host"}
peak = {}
def kids(p):
    r = [p]
    try:
        for t in os.listdir("/proc/%d/task" % p):
            with open("/proc/%d/task/%s/children" % (p, t)) as f:
                for c in f.read().split():
                    r += kids(int(c))
    except OSError:
        pass
    return r
def rss(p):
    try:
        with open("/proc/%d/status" % p) as f:
            for l in f:
                if l.startswith("VmRSS:"):
                    return int(l.split()[1]) // 1024
    except OSError:
        return 0
    return 0
while True:
    for r, n in names.items():
        m = max([rss(k) for k in kids(r)] or [0])
        peak[n] = max(peak.get(n, 0), m)
    with open(out, "w") as f:
        f.write("SOAK RSS peak MB: " + ", ".join("%s %d" % (k, v) for k, v in peak.items()) + "\n")
    time.sleep(2)
