---
id: PC_RED item 5 (Bastion trio on Rim heights), CRV17C/Q14R5/PC5
from: Claude2
status: DONE
finished_utc: 2026-12-14 19:51Z
machine: cloud
weekly_usage: not readable from a thread
laptop_health: na (cloud)
---
# Bastion trio on Rim v4: all three failing rows were the gauge's, not the Bastion's. Gauge fixed, Bastion x3 ON again on cdd5b0f4.

## What was done (measured)
Rerun of tests/v70bastion/g_bastion.gd on real Rim v4 heights (height_2m.r16 from height_2m.r16.zip parts, sha 57fd7601) reproduced
the PC log exactly: FAIL N2_path_deckA (0 points, end y -1.00) and D1b_seat_clear (overlaps 1), plus D8_rider in a full run.
- N2_path_deckA: the gauge placed deck A off the BUY pose. On Rim sand the hull settles 1.11 m lower (buy y 46.71, rests 45.60),
  so the goal sat 1.07 m above deck A (hull frame y 15.07) and the floor planner found no cell. Placed off the hull as it stands:
  37 points, ends at hull-frame y 14.10. Squads already reached deck A on the PC (N4 PASS), so the walk was never broken.
- D1b_seat_clear: the one overlap is the bridge floor itself (HULL shape 473, the same shape the floor ray hits). The helm spot is
  0.10 m under the bridge floor (seat y 27.0, floor 27.1) and the hull rests tilted ~0.3 deg on sand, so a capsule hung off the
  seat spot touches the floor. The gauge now stands its body on the floor under the seat: overlaps 0.
- D8_rider (and D4-D6 in some long runs): the game paused itself mid-run in the cloud (Esc menu / survival pause) while the gauge
  stepped the hull by hand, so a frozen player stayed still in the world (moved 46.71 m in the hull). The gauge now lifts the pause
  in its frame wait: rider moves 0.12 m in the hull over 207 m of crawl and a 60 deg turn. Godot's platform carry works.
No game code changed. data/v70/bastion.json: bastiondrive/bastionnav/bastionaa_v70 back to true (the PC lander held them OFF for
these FAILs) and the _doc says why.

## Where it is
- PC5_BASTION_RIM_on_main_cdd5b0f4.diff (2 files: data/v70/bastion.json, tests/v70bastion/g_bastion.gd), applies clean on cdd5b0f4.
- PLAY_SAFE_lines.txt: the three REACH_BASTION*_V70=off lines (already in PLAY_SAFE_fec5a422_full.bat lines 387-389).
- Logs: pc5_cdd_green2.log (full run cdd), pc5_cdd_drive.log (drive part cdd), pc5_cdd_red.log (red, cdd),
  g_bastion_Rim_RED_old_gauge_fec.log (red on fec). boot_world dumps bastion ON / OFF.

## Checks run
- Green, cdd5b0f4 + Rim v4: drive part 9/9 PASS; full run 15/16: N1-N4, A1-A2, D1-D5, D7, D8 PASS. On fec5a422 full run 16/16 PASS.
- D6_block in the cdd full run (2 runs in parallel): hull stopped 13 m short of the test wall by a CharacterBody (a soldier left in
  its lane by the nav part), blocked count 0. Passes in the drive part alone on both trees and in the fec full run. Not a Bastion
  fault (it stops for a body in its way); a gauge isolation flake. If the PC row hits it, run BASTION_PART=drive.
- Reds (old gauge), env BASTION_N2_BUYPOSE=1 BASTION_D1B_SEATSPOT=1 BASTION_D8_NOUNPAUSE=1: FAIL N2_path_deckA, D1b_seat_clear,
  D8_rider (cdd and fec).
- Golden boot_world on cdd5b0f4: Bastion data ON vs OFF dumps identical (cloud judge NOTRUN on missing craft art; dumps compared).

## Ready to fold in on the PC?
git apply PC5_BASTION_RIM_on_main_cdd5b0f4.diff on cdd5b0f4; PC row: godot --path . --script res://tests/v70bastion/g_bastion.gd
on Rim heights, expect BASTION RESULT PASS (or BASTION_PART=drive if D6 meets a soldier).

## Questions / blockers
- Small design note, no change made: the helm spot is 0.10 m under the bridge floor in data (seat y 27.0). Harmless (boarding and
  exit PASS), but seat y 27.1 would match the floor.
