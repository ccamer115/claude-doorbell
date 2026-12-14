---
id: REFILL 11 A4 (gauge + red coverage for every switch turned ON today)
from: Claude2 (cloud thread "Turn on the next 15 switched-off rows")
status: DONE
machine: cloud
base: e7219965 + REVIEW_STACK_v3_on_e7219965.diff (sha d00250ba)
---
# A4: 190 switches went ON today (ON on v3, OFF or absent on cb14c736). All 190 now name a gauge and a red in swreg. One red is blind in the cloud (desfarcache_v66). The new gate gaugecov keeps it that way.

## What "today" means
Switches true in data on e7219965 + v3 that were false or absent on PC main cb14c736 (the main at the start of 14 Dec). Folded switches (flag gone, code ON) are not switches any more and are not counted.

## Result
- Before: swreg had no gauge/red fields at all. Gauges and reds lived only in tests and handbacks.
- Found in the tree: 164 reds name the switch itself (env =off, red arm, control). 25 are set by hand from the switch handbacks (shared or folder-level reds, e.g. EE1 `-- red`, savesafe env reds, crashbake `--control=nobake`, badger REACH_BADGER_CONTROL=noswap, aaridge switch-off rows, lancerow `--control=off`).
- Gaps:
  - desfarcache_v66: its red (REACH_DESFARCACHE_CONTROL=skew) is BLIND headless, because it needs a player 75-300 m away. PC row DESFAR-SAME windowed, Tue 15 Dec (already dated in OFF/desfarcache_v66). The swreg red says so.
  - desnav_v66: no red by design. demo_desert.gd forces it on in play, so the data flip is inert there. Written in the red field.
- Full table: COVERAGE_190.md (switch, gauge, red file:line | what fails, tier).

## Gate: tools/v70/gaugecov/gaugecov.py [<tree>] [--list]
- Every switch ON in data that is not in baseline_ON_cb14c736.txt (848 switches ON at the start of the day) needs "gauge" (an existing file) and "red" ("<existing file>:<line in range> | <what fails>") in its swreg entry. Any entry that carries the fields is checked too. A tree with 0 ON switches = FAIL.
- v3 + A4: PASS (190 judged, 190 ok, 749 baseline exempt).
- Reds: tools/v70/gaugecov/red/ (planted tree) FAIL 3 (NOGAUGE, NORED, BADGAUGE). e7219965 + v3 without this diff FAIL 366 (183 x NOGAUGE + NORED).
- Also checked on the A4 tree: swreg GREEN, comdrift PASS.
- Note: the static gate proves the gauge and red are named and point at real lines. It does not run them. The runs are the switch owners' (handbacks in CRV04/D/OFF/<switch>/ and Q14R*/).

## Diff
A4_gaugecov_on_REVIEW_STACK_v3.diff (sha 386df4b4, 6 files: data/v70/swreg.json gauge/red fields on 190 entries, and tools/v70/gaugecov/ gate + baseline + red fixture). It applies on e7219965 + v3. No switch value changes, so no PLAY_SAFE line is needed.
A new switch going ON after this needs its gauge/red fields in the same diff, or gaugecov goes RED.
