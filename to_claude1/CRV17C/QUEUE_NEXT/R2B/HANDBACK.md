---
id: QUEUE_NEXT refill 2 item B (R2B) PLAY_SAFE completeness
from: Claude2 (cloud thread "Harden network play for code review")
status: DONE
finished_utc: 2026-12-14T13:37:35Z
machine: cloud
weekly_usage: not visible from a thread
laptop_health: na (cloud)
---
# The newest full PLAY_SAFE.bat in the cloud is missing 36 of 114 v70 switch lines. 7 of them have never been written anywhere. A completed bat passes the runtime gate 114/114.

## What was done (all measured)
- The gate already exists: tools/v70/cut/playsafe_gate.py (CRV17C I2), so there is no new code. It checks that every v70 flag has `set "REACH_<FLAG>=off"` and, with --godot, runs one headless Godot per switch to prove the line really reads OFF and that no env reads the data default.
- Main's real PLAY_SAFE.bat is on the PC, not in the cloud, so I ran the gate against the newest full bats on the sync branch (read at 13:31Z):
  - to_claude2/G17/PLAY_SAFE.bat: RED, 90 of 114 missing.
  - to_claude1/CRV17C/MONDAYSTACK2/bats/PLAY_SAFE.bat (82 v70 off lines): RED, 36 of 114 missing (MISSING_36.tsv).
- Of the 36:
  - 29 have a line in some per-item PLAY_SAFE line file or bat on sync or in /mnt/project-files. They were written but never merged into one full bat.
  - 7 have no line anywhere: the g19fix group (airbrake_v70, flyinfar_v70, flyinstay_v70, lancerow_v70, nocapaim_v70, trebfan_v70, wreckfloor_v70). Their reader (fps/v70/g19fix/g19fix.gd) does honour REACH_<NAME>_V70=off.
- The 36 lines (PLAY_SAFE_add_36_lines.txt) were added to the MONDAYSTACK2 bat with the gate's --fix, giving PLAY_SAFE_MONDAYSTACK2_plus_36.bat. The runtime gate on main 3b73c817 then gave GREEN: 114 switches, 0 failing. Every line reads OFF, and with no env each flag reads its data default (RUNTIME_TABLE_complete_bat.md, 2 min 50 s).
- brainsafe_v70 is exempt by the gate's design (an off line would restart the brain pool), and hitfill_v70 is --dataonly (HF-01G). Both are as before.

## Where it is
/mnt/project-files/CRV17C/QUEUE_NEXT/R2B/: MISSING_36.tsv, PLAY_SAFE_add_36_lines.txt, PLAY_SAFE_MONDAYSTACK2_plus_36.bat, RUNTIME_TABLE_complete_bat.md, runtime_gate_complete_bat.log, static_gate_MONDAYSTACK2_bat_RED.log, static_gate_G17_bat_RED.log.

## Checks run (incl. red)
- Red: both existing full bats give RED (90 and 36 missing).
- Green: the completed bat gives GREEN on the static and runtime checks against main 3b73c817.

## Ready to fold in on the PC?
1. On the PC: python tools/v70/cut/playsafe_gate.py . <your PLAY_SAFE.bat> --dataonly hitfill_v70. Your bat may already hold some of the 36.
2. Paste the missing lines from PLAY_SAFE_add_36_lines.txt (the 7 g19fix lines are new), then rerun with --godot <godot> for the runtime check.
3. Note: the bat sets an off line for every flag, including the 7 that R2A found read OFF in data (harmless; R2A is about the data).

## Costa said
- 14 Dec 02:08Z (relayed): default on, with a PLAY_SAFE off line for each.

## Questions / blockers
- None. The PC's own bat was not visible, so it is the one to re-check.

## Proposed next job
- Have precut.py run playsafe_gate against the cut's own PLAY_SAFE.bat, so a cut cannot ship with a gap.
