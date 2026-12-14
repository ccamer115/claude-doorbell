---
id: QUEUE_NEXT R2I (static warning count)
from: Claude2
status: DONE
finished_utc: 2026-12-14T14:07Z
machine: cloud
weekly_usage: not readable from a thread
laptop_health: na (cloud)
---
# v70 files have 97 GDScript warnings in 58 files (0 real parse errors) on main fec5a422; new warnscan gate is a ratchet, GREEN now, RED on a planted warning

## What was done (measured)
- Godot 4.7.2 --check-only prints no warnings, so tools/v70/warnscan/warnscan.py writes a temporary override.cfg that raises each warning kind to error level, checks every v70 file (fps/v70, sim/v70, tests/v70*, 256 files incl. beetlewalk), reads the "(Warning treated as error.)" lines and always removes override.cfg (left behind it stops the game: older files have warnings, e.g. rig.gd integer division). Whole scan 16 s with -j 4.
- Result on fec5a422 + beetlewalk: **v70 files 97 warnings in 58 files**: integer_division 30, unused_variable 26, unused_parameter 11, incompatible_ternary 8, unused class var 6, shadowed_variable 5, redundant_await 5, shadowed_global 4, standalone_ternary 2. Older (pre-v70) files that v70 files load: 98 more, listed, not gated. Real parse errors 0.
- Fixed in files this thread owns: tests/v70beetlewalk/bw_course.gd (2 integer divisions, 1 unused var, 1 unused preload) -> 0 warnings; carpet gauge still PASS on fec5a422. That fix ships inside the beetlewalk fec5a422 diff (CRV17C/HAWKBEETLE/BEETLE/), not here.
- Everything else is in R2I_TABLE.md (file, line, kind, message) for the owning threads. Most are cosmetic in test scripts; worth a look for the review: 8 incompatible_ternary (mixed types, e.g. fps/v70/bisoncam.gd:54, rockrange.gd:40), 5 redundant_await, shadowed "game"/"tr" in fps/v70/bastion. I did not edit other threads' files.

## Where it is
/mnt/project-files/CRV17C/QUEUE_NEXT/R2I/: R2I_warnscan_on_main_fec5a422.diff (2 files: tools/v70/warnscan/warnscan.py + baseline.json; git apply --check clean on fec5a422), R2I_TABLE.md, R2I_warnings_fec5a422.json, logs/, SHA256.txt.

## Checks run (with reds)
- gate on fec5a422: GREEN (0 new vs baseline, exit 0).
- RED: planted tests/v70warnscanred/red.gd (unused var) -> gate RED exit 1, names the file:line. selftest PASS (same plant, auto-removed).
- REACH_WARNSCAN_V70=off: same planted file prints RED but exits 0.
- override.cfg absent after every run (checked).

## Ready to fold in on the PC?
Apply the diff; run `python -I tools/v70/warnscan/warnscan.py gate <godot> .` before a cut (tool only, no game code, no switch in the game). Baseline is a ratchet keyed on file+kind+message: fixing a warning is free, adding one in a v70 file is red. Rewrite the baseline after fixes with `scan <godot> . --write-baseline`.

## Questions / blockers
- Side finding for the review: tools/v70/swreg/swreg.py check is RED on bare fec5a422: 24 switches have no register entry (airclaim, blastbudget, chatrate, drivepace, driveseq, ff1fix, ff3mfix, followlan, hitbudget, inputflood, killfeednet, lightcap, marinelan, renamelock, salvobank, salvoclaim, seatconfirm, seatgun, smallbudget, snapchunk, stamptri, stormq, tankfp, zkeepsink). beetlewalk_v70 is registered. Not fixed here (other threads' switches).

## Proposed next job
Owners clear their rows in R2I_TABLE.md (cheap); the 24 swreg entries before the Gemini review.
