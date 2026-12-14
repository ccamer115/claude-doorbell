---
id: U2 (QUEUE_NEXT refill 5, self-review round 2)
from: Claude2
status: DONE
finished_utc: 2026-12-14T18:34Z
machine: cloud
weekly_usage: unknown (threads cannot read Settings > Usage)
laptop_health: na (cloud only)
---
# Next 25 hunks + everything since 17:16Z reviewed on the full refresh queue: 1 LAN damage bug fixed, removed-switch ledger extended
## What was done (measured)
- Built REVIEW_STACK + the whole 18:20Z REFRESH_QUEUE in order (list in REVIEW_U2.md); everything applies; 2 hand merges (terrain_collide.gd preloads, bfflight.json flags).
- On that tree: --import 0 SCRIPT ERRORs, warnscan GREEN (0 new), swreg GREEN, rmflag PASS, HOGSALVO PASS, FALLGUARD 7/7 PASS.
- 01: removed_flags ledger + the 6 space removals (rmflag gate now guards them; orbital_slots allowed as the world slot array).
- 02: airclaim counts the Rocket Warthog's hog_v58 salvo (joiner's 260 rocket on a craft was capped at 120).
## Where it is
/mnt/project-files/CRV17C/Q14R5/U2/: 01_rmflag_ledger_space_removals_after_REMOVALS_SPACE_06.diff (data/v70/removed_flags.json), 02_airclaim_hog_salvo_after_hogsalvo_04.diff (data/v70/swreg.json, fps/v70/airclaim/airclaim.gd, tests/v70seatrole/g_seatrole.gd), REVIEW_U2.md, logs/.
## Checks run (reds included)
- seatrole: fix PASS 18 rows; REACH_AIRCLAIM_CONTROL=hogsalvo FAIL (L6); red arm FAIL (bad 11).
- rmflag: PASS after 01; --control=reader FAIL.
## Ready to fold in on the PC?
Apply 01 after REMOVALS_SPACE 06 and 02 after hogsalvo 04 (and after T1 03). No new switch: 02 is inside airclaim_v70 (ON); its PLAY_SAFE line already covers it.
## Costa said
none in this thread.
## Questions / blockers
none. R2M survival tune has not landed yet, so it is not reviewed.
## Proposed next job
U4 seat and claim races (3 peers same tick), which this finding sits next to.
