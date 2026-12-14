# Cut gates on PC main fec5a422 (14 Dec 13:57Z, cloud): switch register GREEN, playsafe_gate GREEN

Base: 3b73c817 + MAIN_3b73c817_to_fec5a422.diff (gz sha 1994545d checked). Two scoped diffs, apply in order:

1. 1_swreg_24_entries_on_fec5a422.diff (data/v70/swreg.json only): the 24 switches that landed with no register entry
   (airclaim blastbudget chatrate drivepace driveseq ff1fix ff3mfix followlan hitbudget inputflood killfeednet lightcap marinelan
   renamelock salvobank salvoclaim seatconfirm seatgun smallbudget snapchunk stamptri stormq tankfp zkeepsink, all _v70), added by
   `swreg.py seed` (owner defaulted to the PM, born 70, expires 73). swreg check: before RED 24 (logs/swreg_before_RED.txt), after GREEN.
2. 2_playsafe_savesafe_readers_on_fec5a422.diff (fps/v70/savesafe/sw.gd only): cause of 4 of the 5 failing rows = the CRV04 C switches
   (cfgmigrate, heldatomic, shastamp, payloadmig) were read through one composed reader the gate can't find ("no reader"). Added one
   literal reader per switch (same behaviour). Runtime probe now: line given -> OFF, no env -> ON, for all four.
   5th failing row = hitfill_v70: data-only by ruling; run the gate with `--dataonly hitfill_v70` and keep NO REACH_HITFILL_V70 line in
   PLAY_SAFE (a line there is itself a FAIL "dead line").

PLAY_SAFE.bat: the PC's current bat is not in the cloud, so I can't name the PC's "1 missing" row. Against the newest bat here
(G17STACK, 13 Dec 21:45Z) 65 lines are missing; all 65 are in PLAY_SAFE_lines_to_add_vs_G17STACK.txt, and the whole bat is
PLAY_SAFE_fec5a422_full.bat. Add whichever of those lines the PC bat lacks (the gate's --fix does the same).

Gate run (cloud Godot 4.7.2, runtime probe = one Godot run per switch with only its line, plus one with no env):
  before (bat with all lines, tree fec5a422): RED 141 switches, 5 failing (4 no reader + hitfill), logs/playsafe_runtime_before.txt
  after (diff 2 + --dataonly hitfill_v70, no hitfill line): GREEN 141 switches, 0 failing, 0 missing, logs/playsafe_runtime_after.txt
