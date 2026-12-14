#!/usr/bin/env python3
"""PAIRSOAK table: reads logs/ps_on and logs/ps_safe (ps_soak.sh), prints a markdown count table + the checkpoint hash compare. Fiction: a video game."""
import json, re, sys, os
from collections import Counter, defaultdict

ROOT = sys.argv[1] if len(sys.argv) > 1 else "logs"

def gd_dict(s):
    try:
        return json.loads(s)
    except Exception:
        return {}

def grab(line, key):
    m = re.search(re.escape(key) + r" (\{.*?\})(?= [a-z_]+ |$)", line)
    return gd_dict(m.group(1)) if m else {}

def arm(name):
    d = os.path.join(ROOT, "ps_" + name)
    out = {"rows": Counter(), "ck": defaultdict(dict), "errors": Counter(), "frame": {}, "misc": {}}
    for fn in sorted(os.listdir(d)):
        if not fn.endswith(".txt") or fn in ("env_v70.txt", "script.txt"):
            continue
        who = fn[:-4]
        for line in open(os.path.join(d, fn), errors="replace"):
            line = line.rstrip("\n")
            if line.startswith("SCRIPT ERROR"):
                out["errors"][(who, line[:110])] += 1
            m = re.match(r"PS(H|A|B) CK (\d+) alive (\d+) hash (\w+) feed (\d+)", line)
            if m:
                out["ck"][int(m.group(2))][who] = (int(m.group(3)), m.group(4), int(m.group(5)))
            if " SUM " in line and line.startswith("PS"):
                ev = grab(line, "ev")
                for k, v in ev.items():
                    out["rows"][(who, "ev." + k)] += v
                m = re.search(r"frame_max_ms ([\d.]+) slow (\d+) frames (\d+)", line)
                if m:
                    out["frame"][who] = (float(m.group(1)), int(m.group(2)), int(m.group(3)))
                for key in ("kf", "survnet", "seatrole", "driveseq", "o2", "rs"):
                    for k, v in grab(line, key).items():
                        if isinstance(v, (int, float)) and not isinstance(v, bool):
                            out["rows"][(who, key + "." + k)] += v
                m = re.search(r"hits_in (\{.*?\})", line)
                if m:
                    for k, v in gd_dict(m.group(1)).items():
                        out["rows"][(who, "hits_in." + k)] += v
                m = re.search(r"chat (\d+)", line)
                if m:
                    out["rows"][(who, "chat_log_lines")] += int(m.group(1))
            m = re.match(r"VEHNET host: .*seat claim on (\S+) \((\w+)\): (\w+)", line)
            if m:
                out["rows"][(who, "vehnet.claim_%s" % m.group(3))] += 1
            if "is now gunner" in line or "is now driver" in line:
                out["rows"][(who, "vehnet.role_line")] += 1
            m = re.match(r"LANVEH (host|join): (.*)", line)
            if m:
                k = "lanveh." + re.sub(r"[^a-z]+", "_", m.group(2).split(":")[0].lower())[:40]
                out["rows"][(who, k)] += 1
            m = re.match(r"NETHIT host (.+?): claim", line)
            if m:
                out["rows"][(who, "nethit." + m.group(1))] += 1
            m = re.match(r"PS[AB] (\S+) kills (\d+)/(\d+)", line)
            if m:
                out["rows"][(who, "kills." + m.group(1))] += int(m.group(2))
                out["rows"][(who, "tried." + m.group(1))] += int(m.group(3))
    return out

A1 = sys.argv[2] if len(sys.argv) > 2 else "on"
A2 = sys.argv[3] if len(sys.argv) > 3 else "safe"
on, safe = arm(A1), arm(A2)
keys = sorted(set(on["rows"]) | set(safe["rows"]))
print("| process | count | stack ON | PLAY_SAFE | differs |")
print("|---|---|---|---|---|")
for k in keys:
    a, b = on["rows"].get(k, 0), safe["rows"].get(k, 0)
    print("| %s | %s | %s | %s | %s |" % (k[0], k[1], a, b, "**yes**" if a != b else ""))
print()
print("| process | frame max ms ON | slow>50ms ON | frames ON | frame max SAFE | slow SAFE | frames SAFE |")
print("|---|---|---|---|---|---|---|")
for w in sorted(set(on["frame"]) | set(safe["frame"])):
    a, b = on["frame"].get(w, ("-",) * 3), safe["frame"].get(w, ("-",) * 3)
    print("| %s | %s | %s | %s | %s | %s | %s |" % (w, *a, *b))
for nm, x in (("ON", on), ("SAFE", safe)):
    print()
    print("Checkpoints %s (alive cov count, hash of alive net ids, feed lines) per process:" % nm)
    for cy in sorted(x["ck"]):
        row = x["ck"][cy]
        hs = {v[1] for v in row.values()}
        print("- cycle %d: %s -> %s" % (cy, "; ".join("%s %d/%s/%d" % (w, *row[w]) for w in sorted(row)), "SAME" if len(hs) == 1 and len(row) > 1 else ("ONE" if len(row) == 1 else "DIFFER")))
    print()
    print("SCRIPT ERROR families %s (process, first 110 chars, count):" % nm)
    for (w, e), n in sorted(x["errors"].items(), key=lambda t: -t[1])[:25]:
        print("- %s %d x %s" % (w, n, e))
