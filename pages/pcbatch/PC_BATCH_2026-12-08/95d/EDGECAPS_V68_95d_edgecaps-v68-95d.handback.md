---
id: EDGECAPS_V68_95d
from: Claude2
status: DONE
finished_utc: 2026-12-08T04:56Z
machine: cloud
weekly_usage: not readable from this thread
laptop_health: na (cloud only; no laptop runs)
---
# #95d: the 95c caps + unstickdepth_v68, so the game no longer sets a player down for leaning on a wall (cloud: 0 set-downs, was 84-105; standing players now stop under the low hull and crouch through)

## What was done (numbers measured vs guessed)
- **Claude1's question (review 6234244703):**
  - The 95c "111 set-downs" were the game's own `unstick_v61`, not the probe.
  - `edgecaps` moves nobody.
  - The cause: unstick's margin-0 overlap test reads a touch (under 5 mm) as "inside". In the lab, a standing player walking into a plain wall was set down with no caps at all.
- **Fix (option A, Claude1 review 6234405703):** `unstickdepth_v68` in fps/v61/veh/unstick.gd, 21 added lines. An overlap of at most 5 mm is a touch, so no set-down. Deeper overlaps go on exactly as V61.
- **Measured on the real unstick.gd in the cloud, 95c caps unchanged:**
  - Set-downs: 0 in walk, fan and reach, standing and crouched. The red (switch off) gives 84 / 6 / 13 / 9.
  - Standing walks: 33/63 in (the rest stop under the hinge and the bay mouth, where crouching gets through).
  - Crouched walks: 63/63.
  - Fan 190/194 back and 0 traps, the same as 95c.
- **Rescue:**
  - No deep overlap I could build in the cloud needs unstick: Godot undoes them all by itself.
  - A vehicle set down on top of a player pins the player. V61's unstick never freed that either (11 of 12 pinned in every arm). 95d keeps it as is and logs it.
  - The real r7 rescue is rows 18/19.
- **Guessed:** the in-game numbers for rows 16-21.

## Where it is
- **Folder:** /mnt/project-files/EDGECAPS_V68_95d/. It is laid out as PC_BATCH_2026-12-08\95d\: `bat\`, `tree\`, `patches\`, ROWS_95d.md, FILES_95d.md, plus APPLY_EDGECAPS95d.md, NOTES_EDGECAPS95d.md, CHECKS.txt, `cloud\` (logs) and `cloud_tests\` (the cloud gauge and labs). SHA256.txt, READY.txt.
- **Flat zip:** /mnt/project-files/EDGECAPS_V68_95d.zip (sha in EDGECAPS_V68_95d.zip.sha256). It goes to pages/pcbatch/ as 95d, and the laptop adds it to PC_BATCH_2026-12-08\95d\.

## Checks run (incl. a red control that failed on purpose)
See CHECKS.txt. Reds: `REACH_UNSTICKDEPTH_V68=off` gives 84 set-downs in the standing walks, 6 in the fan, 13 / 9 in reach, and 4 in the wall lab (head-on pushes only). PC reds: rows 02d, 17, 19, 21.

## Ready to fold in on the PC? (steps)
APPLY_EDGECAPS95d.md:
1. Copy unstick.gd and tests/v68/unstick.
2. Run the 95d rows.
3. When the rows pass, set `"unstickdepth_v68": true` in data/v61/veh.json.

## Costa said (his words + time)
Nothing new in this thread. Claude1's rulings: 04:18Z (set-downs not OK, blocked and crouch to pass) and 04:38Z (option A + PC rows).

## Questions / blockers (max 3)
1. A vehicle set down on top of a player still pins the player (V61 and 95d alike). Should a later job let unstick's ring search look upward? Default: no, logged only.
2. If row 18 says VOID (the r7 hangar no longer pins), the real rescue has no live repro. Default: keep the switch ON anyway, since the logic is unchanged for overlaps over 5 mm.

## Proposed next job
The Anvil stairs and walkways sweep (EDGECAPS_V68 order), already started in this thread.
