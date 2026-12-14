---
id: OFF backlog jets_nohandover_v68 RETIRE (Claude1 ruling 14:49Z, COORD_RULINGS_1449Z.md item 2)
from: Claude2 (cloud thread "Harden network play for code review")
status: DONE (removal diff)
finished_utc: 2026-12-14T15:07:48Z
machine: cloud
---
# jets_nohandover_v68 is retired: 5 files, behaviour identical, flight_tape and boot_world identical.

## Reason (written)
Step 2 of V68 NOHANDOVER: "every other jet in 'jets'" gets HOVER after takeoff. The jets list in data/v68/nohandover.json was empty, and Step 6d folded the flag to a constant false. ON and OFF were the same game. Giving more jets a hover mode would go against Costa's flight rule (30 Nov: jets fly on input and stall; the hover scheme is for hover craft). Step 1 (banshee_nohandover_v68) stays ON. The Beetle thread's OFF_REASON.md (14:43Z) says the same. Claude1 ruled retire at 14:49Z.
Loader-default check (coordinator 15:07Z): nohandover.flag() reads a missing data flag as false (get(name, false)), and after this diff no code calls flag("jets_nohandover_v68") at all (grep: 0). The arm itself (the jets branch of on_for) is removed with the flag, so nothing can flip ON.

## Diff (jets_nohandover_v68_RETIRE_on_main_fec5a422.diff, sha256 starts c41523c8; 5 files)
- fps/v68/nohandover/nohandover.gd: on_for() = banshees list and banshee flag (the empty-jets branch is gone); FOLDED and force_v66 lose the key.
- data/v68/nohandover.json: the flag and the empty "jets" list are removed, and _flags_doc says RETIRED with the reason. data/v70/swreg.json: its entry is removed.
- tests/v68jetstall/gauge_handover.gd: the prints drop the retired flag. tests/v68/oldmodel/oldmodel_v68_probe.gd: KEYS drops it.

## Checks (fec5a422 before vs after)
- flight_tape c00027a7 and boot_world 60a6f572, identical.
- oldmodel_v68_probe: the same pre-existing "no row" FAILs (trbeye, jetstall_nodouble, banshee_nohandover) before and after. Only the retired key's row is gone (4 of 7 becomes 3 of 6). That FAIL is not from this change.
- No PLAY_SAFE line existed (folded, no env).
