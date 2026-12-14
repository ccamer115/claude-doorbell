---
id: U5 (QUEUE_NEXT refill 5, 14 Dec)
from: Claude2
status: DONE
finished_utc: 2026-12-14T18:59Z
machine: cloud
weekly_usage: not readable from a thread
laptop_health: na (cloud)
---
# U5: 3 longest v70 functions split, 48 named constants replace 58 bare-number uses, behaviour identical, goldens 6/6 identical

## What was done (numbers measured vs guessed)
- Scan of fps/v70 on fec5a422 + REVIEW_STACK (measured, tool tools/v70/u5scan/u5scan.py): 884 functions, 5 of 60+ lines, 22 of 40+; 278 bare numbers in 60 files.
- Split, same steps in the same order, same return strings:
  - joinhit.gd check 82 -> 16 lines (+ _check_seat, _check_victim, _check_rate)
  - stormwarm.gd _spawn 72 -> 13 (+ _spawn_label, _spawn_sprite, _spawn_mesh)
  - aigren.gd try_throw 66 -> 14 (+ _release, _start_windup; rng calls unchanged)
- Named constants with a comment each, same literal values, in 7 files: stormwarm (9), joinhit (5, CHEST_UP_M used 3x), killfeednet (7), Bastion helm (10), stormvol (11), trebmissile (4), aigren (2). Bare numbers 278 -> 220; 60+ line functions 5 -> 2.
- Constants, not data rows: the coordinator asked for data rows, the refill says "split or name constants (behaviour identical)". A data row adds a load path and a default that can drift from the JSON (the V58 MISSING-flag trap), so named file-top consts were used. The rest are listed with reasons in SCAN_TABLE.md.
- No new switch: a pure refactor with no behaviour change (as perfload T4 v2). No PLAY_SAFE line needed; a revert is the diff.

## Where it is
/mnt/project-files/CRV17C/Q14R5/U5/
- u5_longfn_magic_on_REVIEW_STACK_fec5a422.diff (sha256 in SHA256.txt, 8 files, +354/-140, applies clean on a fresh fec5a422+REVIEW_STACK worktree)
- SCAN_TABLE.md: top 15 functions and top 30 files by bare numbers, with the action or why each was left
- logs/: report_before/after, u5scan red, module gauges A (base) and B (U5), golden B check + A/B compare
- tools/: mods.sh (module gauge runner), goldcmp.py

## Checks run (incl. a red control)
- Gate tools/v70/u5scan/u5scan.py check: GREEN on U5; RED (51 problems) on the stack without the U5 code = red control.
- Module gauges A/B (base vs U5), cloud rig: joinhit (+ red), splashhit, ff3m on, trebmissile, dbmissilefx, stormvol, stormwarm, aigren (+ red): verdicts and rows the same. Row differences seen (joinhit A5 3 vs 4 applied, joinhit red A7 refusal text, trebmissile 34 vs 35 ray points, dbm 1.05 vs 1.06 s) also differ between two base runs (wall-clock token bucket / timing), so they are noise. aigren TIME (informational) 1998 vs 2078 ms for 60,000 calls: +1.3 us per call from the extra function call (cloud, one run each).
- Bastion gauges g/f abort (exit 134) and s times out on the cloud rig on BOTH base and U5; their rows before the abort are the same except timing fields. Bastion helm got constants only, no split.
- Goldens: GOLDEN_DIRECT check, dumps compared with the base dumps: 6/6 IDENTICAL (boot_world, damage_table, flight_tape, hit_table, soldier_trace, wave_schedule). Cloud verdicts as on base (hit_table/soldier_trace stand-in art, boot_world/flight_tape NOTRUN).
- --import 0 script errors; warnscan GREEN (0 new); swreg GREEN; dupkeys GREEN.
- deadcode.py reads FAIL on the stack itself (4 unused fps/v70/savesafe/sw.gd *_on funcs); U5 adds none.

## Ready to fold in on the PC? (steps)
1. git apply u5_longfn_magic_on_REVIEW_STACK_fec5a422.diff on the REVIEW_STACK tree (any position after joinhit/stormwarm/aigren/killfeednet/bastion/stormvol/trebmissile items).
2. python3 -I tools/v70/u5scan/u5scan.py check . -> GREEN.
3. Goldens 6/6 must stay identical (no game behaviour changed).

## Costa said
Nothing new in this thread.

## Questions / blockers
- hawkfloat.gd 0.26 (x2) has no written meaning; not named on a guess.

## Proposed next job
Name the bastion/aa.gd and respawnsync numbers (listed), and split rockvar.prepare / rockcell.end_for on the laptop where real rock art can check them.
