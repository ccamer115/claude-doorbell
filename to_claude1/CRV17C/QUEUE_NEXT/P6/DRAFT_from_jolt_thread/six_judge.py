#!/usr/bin/env python3
"""P6 SIXSOAK judge (tests only). Fiction: a video game.
  python3 -I tests/v70sixsoak/six_judge.py logs/six_<tag> [--ranges tests/v70sixsoak/ranges.json]
Reads host.txt (PSH PERFMON / PSH CHURN / PSH LEAK lines, every 20 s) and the joiner logs; drops the first WARM_S (1200 s: load, first
waves, pools filling); fits a straight line (least squares) per hour to nodes, objects, resources, mem_mb, marker_rows; sums churn
(nodes added / fresh materials per second); compares frame p95/p99 of the first and the last 30 minutes. Each number is checked against
ranges.json (the expected ranges, written from the cloud dry run + the longrun soak; PC numbers replace them after the first PC run).
Exit 0 PASS, 1 FAIL (a number out of range; the line says which), 3 INCOMPLETE (run shorter than min_s, host gone, no PERFMON lines).
"""
import json
import os
import re
import sys

PM = re.compile(r'^PSH PERFMON t (\d+) ([\d.]+) ms p50\s+([\d.]+) p95\s+([\d.]+) p99\s+worst (\d+)\s+hitches (\d+).*?marker_rows (-?\d+) \| nodes (\d+) objs (\d+) res (\d+) mem_mb (\d+)')
CH = re.compile(r'^PSH CHURN t (\d+) added (\d+) removed (\d+) fresh_mat (\d+) fresh_mesh (\d+)')


def slope(pts):
    n = len(pts)
    if n < 3:
        return 0.0
    mx = sum(p[0] for p in pts) / n
    my = sum(p[1] for p in pts) / n
    den = sum((p[0] - mx) ** 2 for p in pts)
    return 0.0 if den == 0 else sum((p[0] - mx) * (p[1] - my) for p in pts) / den * 3600.0


def main():
    d = sys.argv[1] if len(sys.argv) > 1 else "."
    rp = sys.argv[sys.argv.index("--ranges") + 1] if "--ranges" in sys.argv else os.path.join(os.path.dirname(os.path.abspath(__file__)), "ranges.json")
    R = json.load(open(rp))
    host = open(os.path.join(d, "host.txt"), errors="replace").read().splitlines() if os.path.exists(os.path.join(d, "host.txt")) else []
    pm = [m.groups() for m in (PM.match(x) for x in host) if m]
    ch = [m.groups() for m in (CH.match(x) for x in host) if m]
    errs = sum(1 for x in host if "SCRIPT ERROR" in x)
    for f in sorted(os.listdir(d)):
        if f.endswith(".txt") and f not in ("host.txt", "script.txt", "env.txt"):
            errs_j = sum(1 for x in open(os.path.join(d, f), errors="replace") if "SCRIPT ERROR" in x)
            print("SIXJUDGE joiner %s SCRIPT ERROR %d" % (f, errs_j))
            errs += errs_j
    warm = float(R.get("warm_s", 1200))
    rows = [tuple(float(v) for v in g) for g in pm if float(g[0]) >= warm]
    out = {"pm_lines": len(pm), "span_s": (rows[-1][0] - rows[0][0]) if rows else 0}
    if not rows or out["span_s"] < float(R.get("min_s", 9000)):
        print("SIXJUDGE INCOMPLETE: %d PERFMON lines, %.0f s after warm-up (need %s s)" % (len(pm), out["span_s"], R.get("min_s", 9000)))
        print("SIXJUDGE RESULT INCOMPLETE")
        return 3
    t = [r[0] for r in rows]
    for name, i in (("nodes_per_h", 7), ("objs_per_h", 8), ("res_per_h", 9), ("mem_mb_per_h", 10), ("marker_rows_per_h", 6)):
        out[name] = round(slope([(r[0], r[i]) for r in rows]), 1)
    out["marker_rows_max"] = max(r[6] for r in rows)
    half = 1800.0
    first = [r for r in rows if r[0] <= t[0] + half]
    last = [r for r in rows if r[0] >= t[-1] - half]
    avg = lambda rs, i: sum(r[i] for r in rs) / max(1, len(rs))
    out["p95_first_ms"], out["p95_last_ms"] = round(avg(first, 2), 2), round(avg(last, 2), 2)
    out["p99_first_ms"], out["p99_last_ms"] = round(avg(first, 3), 2), round(avg(last, 3), 2)
    out["p99_drift_pct"] = round((out["p99_last_ms"] / out["p99_first_ms"] - 1.0) * 100.0, 1) if out["p99_first_ms"] else 0.0
    out["hitches_per_h"] = round(slope([(r[0], r[5]) for r in rows]), 0)
    chr_ = [tuple(float(v) for v in g) for g in ch if float(g[0]) >= warm]
    sp = (chr_[-1][0] - chr_[0][0]) if len(chr_) > 1 else 0
    out["added_per_s"] = round(sum(c[1] for c in chr_[1:]) / sp, 2) if sp else -1
    out["fresh_mat_per_s"] = round(sum(c[3] for c in chr_[1:]) / sp, 2) if sp else -1
    out["script_errors"] = errs
    bad = []
    for k, (lo, hi) in R["ranges"].items():
        v = out.get(k)
        ok = v is not None and lo <= v <= hi
        print("SIXJUDGE %-18s %10s  want %s..%s  %s" % (k, v, lo, hi, "ok" if ok else "OUT"))
        if not ok:
            bad.append(k)
    print("SIXJUDGE numbers %s" % json.dumps(out, sort_keys=True))
    print("SIXJUDGE RESULT %s" % ("PASS" if not bad else "FAIL " + " ".join(bad)))
    return 0 if not bad else 1


if __name__ == "__main__":
    sys.exit(main())
