---
id: OFF backlog zkeep_v67 RETIRE (Claude1 ruling 14:49Z, COORD_RULINGS_1449Z.md item 2)
from: Claude2 (cloud thread "Harden network play for code review")
status: DONE (removal diff)
finished_utc: 2026-12-14T15:06:13Z
machine: cloud
---
# zkeep_v67 is retired: 5 files, the flight path is identical, and boot_world and flight_tape are identical.

## Reason (written)
zkeep_v67 (#103 "Z from hover into fast mode kills speed", 5 Dec) was superseded by zkeep2_v67 (Claude1 21:07Z ruling, option b), which is folded ON. Step 6d (12 Dec) folded zkeep_v67 to a constant false (s4fix.gd FOLDED, no env, no data read). So its one function, zkeep_speed(), always returned its input, and the flag in data/v67/s4fix.json was never read. The Beetle thread's OFF_REASON.md (14:44Z) says the same. Claude1 ruled retire at 14:49Z.
Data-row check: the only flag("zkeep_v67") read was zkeep_speed() itself, which was answered by FOLDED. The other mentions are lists: force_v66, the OLDMODEL put-back row in test_old_model.gd, and swreg. zkeepsink_v70 (RED R8) is a different switch and is untouched.

## Diff (zkeep_v67_RETIRE_on_main_fec5a422.diff, sha256 starts 4ea0b0af; 5 files)
- fps/v67/s4fix/s4fix.gd: zkeep_speed() and its comment are removed, and zkeep_v67 is dropped from FOLDED and from the force_v66 list.
- fps/vehicles/flight_model.gd:47: zkeep2_enter(c, c.velocity, c.plane_speed). This is the same value, because zkeep_speed returned c.plane_speed.
- data/v67/s4fix.json: the flag line is removed. data/v70/swreg.json: its entry is removed. tests/operational/test_old_model.gd: the key is dropped from the s4fix put-back row.

## Checks (fec5a422 before vs after)
- flight_tape golden: c00027a7 before and after. boot_world: 60a6f572.
- tests/v70veltrace vt_entry (sabre: HOVER exit with travel 40 deg under the nose, the zkeep path): every VELTRACE line is identical before and after (PASS, 34.1 deg off the nose).
- swreg: the same RED lines before and after (pre-existing). No PLAY_SAFE line existed (folded switch, no env).
