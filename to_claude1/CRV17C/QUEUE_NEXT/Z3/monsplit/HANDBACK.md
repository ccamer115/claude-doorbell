---
id: Z3 part 2 - MON_1 EXTRA splits on e7219965
from: Claude2
status: DONE (cloud); PC golden 6/6 + test_sm_transport owed
finished_utc: see STATUS line
machine: cloud
weekly_usage: not readable from a thread
laptop_health: na (cloud)
---
# brain.gd 1,767, wave.gd 1,729, motion.gd 1,640 lines each split into 3 files on e7219965, no behaviour change, no switch (pure refactor)

MON_1 EXTRA (J-20261214-10): 0011/0012 were delivered on cb14c736 and 0010 parked; none of the three ever landed on main. Redone on e7219965:
- motion: 0012 as delivered (motion.gd unchanged since cb14c736).
- wave, brain: split at cb14c736, then every main change since (wave 2 hunks, brain 21 hunks: AIR-01 aigren/aifiremove/aidiff/aitells, nearmiss,
  friendline, raybudget, SimLodV65 removal) placed into the part that holds that code. Line check: every line of e7's unsplit file is in the 3 parts
  (0 lost; only the split's headers/extends added).
| file | parts (lines) |
|---|---|
| fps/merge02/brain.gd | brain_base.gd 496 (fields, consts, knowledge, being hit) <- brain_act.gd 521 (movement, aim, trigger) <- brain.gd 760 |
| sim/merge02/wave.gd | wave_base.gd 377 <- wave_flight.gd 602 (lane F1 3D flight) <- wave.gd 768 |
| fps/merge021/motion.gd | motion_base.gd 414 <- motion_sim.gd 393 <- motion.gd 845 |
Callers still load brain.gd / wave.gd / motion.gd.

## Checks (cloud, e7219965 unsplit = A, split = B)
- Structure gauges: tests/v70brainsplit (206 names, list updated for main's 10 new names and SimLodV65 removed), v70wavesplit (81), v70motionsplit (184): PASS; red BS_RED=1 -> FAIL.
- Source scanners that read brain.gd text now read the 3 parts: tests/v70friendhost FLWIRE, tests/v70nearmiss REAL, tests/v70aitells FLANKHOOK (red: the old scanner on the split tree FAILs FLWIRE / NEARMISS-REAL).
- A/B behaviour, 18 gauges, normalised output (object ids and ms stripped), ab/A_*.norm vs ab/B_*.norm: identical for f1_flight (3D wave flight), test_wave, test_spacing_escorts, test_int_escort, test_waves, memage, aitells, aifiremove, nearmiss, friendhost (label text only), test_coveruse (only the wall-clock 'frames not 1/60 s' count differs, 837 vs 839), test_foefire, test_fixlate, test_shots, test_r7wave_track, r7contact, fold_gate_j96, test_architecture. Exit codes equal in every row (old FAIL rows are on e7219965 already).
- Gates on B: dupkeys GREEN, swreg GREEN, u5scan GREEN, deadcode PASS.
- Not run in cloud: golden 6/6 and soldier_trace A/B (needs the PC .so + art); tests/v58/test_sm_transport (times out in cloud, >300 s).

## Files
Z3_MON1_splits_on_e7219965.diff (29 files, git apply --check clean on e7219965; independent of the Z3 survadmit/beetlelines diff). SHA in ../SHA256.txt.
## PC rows owed
Golden 6/6 split vs unsplit; tests/v58/test_sm_transport.gd once.
