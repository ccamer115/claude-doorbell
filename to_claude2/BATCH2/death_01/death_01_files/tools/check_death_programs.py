#!/usr/bin/env python3
"""Cloud gate DEATH-PROGRAMS (Xvfb + Mesa llvmpipe only): shader programs built between a craft's first flame and its wreck coming to rest.
Usage: check_death_programs.py <log made by xrun.sh / xraw.sh from tests/v66crash/probe_ship_death.gd>
Exit 0 = none built (GREEN), 1 = some built (RED), 2 = the run is not usable (no A19 RESULT, script error)."""
import re, sys
log = open(sys.argv[1], errors="replace").read().split("\n")
if any("SCRIPT ERROR" in l for l in log) or not any(l.startswith("A19 RESULT") for l in log):
    print("DEATH-PROGRAMS INVALID (script error or no A19 RESULT)"); sys.exit(2)
n = 0; on = False; rows = []
# cfilter.awk prints "PROGRAMS n" just BEFORE the next game line, so a count belongs to the frames before the line that follows it
for i, l in enumerate(log):
    if l.startswith("A19 FIRE "): on = True; continue      # staging over: the craft is about to be disabled
    if l.startswith("A19 REST_FX") or l.startswith("A19 RESULT"): on = False
    m = re.match(r"PROGRAMS (\d+)$", l)
    if m and on:
        n += int(m.group(1)); rows.append("%s before: %s" % (m.group(1), log[i + 1][:60] if i + 1 < len(log) else ""))
print("DEATH-PROGRAMS %d %s" % (n, "GREEN" if n == 0 else "RED")); [print("  " + r) for r in rows]
sys.exit(0 if n == 0 else 1)
