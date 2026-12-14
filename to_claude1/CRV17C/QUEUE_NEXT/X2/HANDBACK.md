---
id: X2 (refill 8)
from: Claude2
status: DONE
finished_utc: 2026-12-14T20:37Z
machine: cloud
weekly_usage: not readable from a thread
laptop_health: na (cloud)
---
# X2: the last two 60+ line v70 functions split; 0 functions of 60+ lines left; behaviour identical, goldens 6/6 identical

## What was done
The code-review long-function gate (tools/v70/u5scan/u5scan.py report) still flagged 2 functions of 60+ lines on REVIEW_STACK v2 / e7219965:
- fps/v70/chingun/chingun.gd ai_tick 63 -> 35 lines: the firing tail moved to _ai_fire, which picks _ai_fire_vulture (turret slew, bore check, round) or _ai_fire_craftgun (craftguns row). ai_tick counts ai_rounds when _ai_fire returns true, exactly where it did before. Same calls in the same order.
- fps/v70/snapchunk/snapchunk.gd host_send 62 -> 15 lines: per joiner, _sections (delta-code each bucket on the joiner's acked base, shared cache) then _pack_send (datagram packing). Byte layout and send order unchanged; the now-unused local n was dropped.
- u5scan SPLIT_MAX gains both (max 40 / 20 lines), so the gate keeps them split.
Now: 60+ lines 0 (was 2), 40+ lines 18 (was 20). The rest stay as listed in Q14R5/U5/SCAN_TABLE.md with reasons. No new switch (pure refactor).

## Where it is
/mnt/project-files/CRV17C/QUEUE_NEXT/X2/X2_longfn_on_e7219965.diff (sha256 in SHA256.txt; 3 files). Applies clean on e7219965 (cdd5b0f4 + MAIN_cdd5b0f4_to_e7219965). The three touched files are byte-identical on REVIEW_STACK v2 and e7219965, so the A/B checks below (run on cdd5b0f4 + v2) hold for e7219965.

## Checks run
- u5scan check GREEN; red = the two files without the split: RED (2 problems, logs/x2_u5scan_red.txt).
- Gauges A/B, cloud rig cdd5b0f4 + v2: g_snapchunk PASS both, its red FAIL both; g_vsnapchunk PASS both, red FAIL both; probe_cg / probe_cg_ri rows identical A/B.
- Limitation: probe_cg / probe_cg_ri already FAIL on the base in the cloud (stand-in craft: AI chin rounds 0, the fire path is never reached), so the cloud doesn't exercise _ai_fire itself. PC row: tests/v70chingun/probe_cg.gd with real craft, before/after, expect the same rows.
- Goldens 6/6 dumps IDENTICAL A/B. warnscan GREEN (0 new), --import 0 script errors, swreg / dupkeys GREEN, deadcode PASS (on e7219965 + X2).
