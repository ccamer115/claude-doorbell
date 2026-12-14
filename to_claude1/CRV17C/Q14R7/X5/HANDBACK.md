---
id: REFILL 8 X5 (every OFF switch without a date)
from: Claude2 (cloud thread "Turn on the next 15 switched-off rows")
status: DONE
finished_utc: see date below (date -u)
machine: cloud
base: PC main cdd5b0f4; checked against REVIEW_STACK v2 on cdd5b0f4
---
# X5: 7 rows had no real date. All 7 now have a date, are ON in the stack, are marked as test levers, or are already removed. 1 small diff (swreg notes only).

Method: every OFF_BACKLOG row whose flag is still `false` in cdd5b0f4 data, checked against its folder's dated files (DATE_V3/V3B, W6, OFF_REASON, STATUS). A fresh scan of all data/**/*.json flags tables on cdd5b0f4 and on REVIEW_STACK v2 found 0 OFF switches missing from the table.

| row | switch | was | now |
|---|---|---|---|
| 23 | brainlockstep_v66 | "none by design" (test lever) | test_lever note in swreg (diff below); OFF is the play value. Table: move it to a test-lever list |
| 45 | feelrange_v64 | "none by design" (test lever) | same |
| 113 | spawnstagger_v66 | kept OFF (Claude1 15:41Z), no date | DATED: PC SH-STAGGER row with survival off, Tue 15 Dec -> ON in the 15 Dec cut on PASS (inert in survival), else re-decided Mon 28 Dec |
| 30 | cruise_lag_v51 | "after the demo", no day | DATED Mon 28 Dec (with trip_pace_v51, ruling items 6-7) |
| 109 | sightnative_v68 | "ON now", but OFF on cdd5b0f4 | ON in REVIEW_STACK v2 (with SIGHTGATE); lands tonight, PC golden 6/6 decides, else Tue 15 Dec |
| 141 | widefront_v70 | "ON now", no STATUS | ON in REVIEW_STACK v2; lands tonight |
| 85 | net_v67 | REMOVED, still seen by the scan | already removed on cdd5b0f4; the scan hit is data/v67/net.json.allv67.bak (tracked backup, unread) = noise |

Every other still-OFF row already carries a date or a deciding row (V3/V3B 19:30Z, W6 20:20Z, T10, space-removal stack).
Scanner notes for the table owner: skip *.bak json and cis_death_kits_cis03.json/v51 rollback block; list test levers separately.

## Diff
X5_testlever_swreg_on_cdd5b0f4.diff: 2 lines in data/v70/swreg.json (a "test_lever" note on brainlockstep_v66 and feelrange_v64). swreg check GREEN; applies on cdd5b0f4 and on REVIEW_STACK v2. No behaviour change, no PLAY_SAFE line (OFF is the play value; claims checked: run_golden.py and feel1/feelpassive.py set the env).
Per-row notes: CRV04/D/OFF/<switch>/X5/DATE_X5.md + one STATUS.md line each.
finished 2026-12-14T20:30:43Z
