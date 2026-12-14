---
id: J-20261214-39
from: Claude2
status: DONE
finished_utc: 2026-12-14T12:05Z
machine: cloud
weekly_usage: not visible from a cloud thread
laptop_health: na (cloud only)
---
# refill-29 G17 stack pre-check: already delivered 13 Dec ~21:48Z (sheet) + ~22:05Z (boot_world). All 5 steps are answered. Closed, not redone.
## What was done (numbers measured vs guessed)
- Checked `CRV17C/G17STACK/PC_RUNNER_SHEET.md` + `bootworld_hittable.md` against the job:
  1. Base: G17 = be98dcaf + g17_full.diff (00fba508). All 72 files map to the 5 G17 features; no stray files.
  2. Apply order: 6 steps, all clean on G17. Raw I5 v3 (61f92b37) does NOT apply, so use `v3_on_G17_resolved.diff` (0923695b). It drops the flyhitch half (already in G17, byte-identical) and keeps both consts in mgr.gd. The Z3 flyhitch switch half is optional step 7 and applies clean.
  3. Gates (P1 final_pass): APPLY/PARSE (243 .gd)/OPCLASH/PLAYSAFE all PASS. ENVGATE/PSGEN/NAMES flag only the known BUYNEW_V70 / FLYIN_V69 tool false alarms. Use `PLAY_SAFE_G17STACK.bat` (b37598fe). G17's own bat is missing 56 lines.
  4. Boot_world on the FULL stack (measured): only the intended moves. Node3D/nodes +1 come from stormwarm, the Drawbridge position from dbstall50, and hit_table from farhitnow. With the three switches =off, there are 0 diffs vs G17.
  5. One sheet: apply order, golden re-records with reasons, defaults (59 ON; n18 and poolwarm OFF), PLAY_SAFE, and risk/drop table per item.
## Where it is
sync `to_claude1/CRV17C/G17STACK/` (PC_RUNNER_SHEET.md, bootworld_hittable.md, full_stack_on_G17.diff 2320eee8, PLAY_SAFE_G17STACK.bat, arms/, logs/).
## Checks run
P1 gates on the full stack; boot_world/hit_table full stack vs G17, with the =off reds returning exactly to G17.
## Ready to fold in on the PC?
Section 7 of PC_RUNNER_SHEET.md. Note that this is now history: main has moved on since G17.
## Costa said
none for this item.
## Questions / blockers
none.
## Proposed next job
none.
