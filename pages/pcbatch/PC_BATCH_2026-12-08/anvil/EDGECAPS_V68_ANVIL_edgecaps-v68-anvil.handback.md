---
id: EDGECAPS_V68_ANVIL
from: Claude2
status: DONE
finished_utc: 2026-12-08T05:58Z
machine: cloud
weekly_usage: not readable from this thread
laptop_health: na (cloud only; no laptop runs)
---
# Anvil: every Anvil stair flight with a floor at its foot can now be walked up and down (was 0), and no edge lock is left that a walk reaches (was 8 on the box collision, 7 merged). 64 loader caps behind edgecaps_v68; models untouched.

## What was done (numbers measured vs guessed)
- **Stairs (measured in the cloud):**
  - The art collision builds each stair as one box per tread, and the player has no step-up. It climbs a box riser up to 0.10 m. Anvil risers are 0.14-0.20 m, so 0 of 16 climb runs got up (8 flights, standing and crouched).
  - **Fix:** 7 walk-only ramps (layer 512, so shots still hit the treads), on the nosing line + 5 mm.
  - **Result:** 14 of 16 up and 15 of 16 down, on both collision arms. The misses are the air pad crew treads: no floor lies at their foot, so a ramp there would be a floor in the air. The Command's basement flight lies under the ground (no ramp).
- **Edge locks (measured in the cloud):**
  - Sweep + confirm, caps off: 59 locked poses (box collision) and 35 (merged).
  - A walk into each pose locks at 8 (box) and 7 (merged). That is 4 edges plus the barracks guidon pocket.
  - **Fix:** 57 upright cylinders: 21 rounded box corners (3 cm) and 36 end posts on rails and gate guides (the GB3c rule).
  - **Caps on:** walk-in locks 0 and 0. The stricter caps-on sweep (every capped edge tested against its cap, 168,008 spots) finds 1 pose, and a walk into it never locks. On the merged collision it finds 0 poses (168,186 spots).
  - **Control:** the same caps moved 100 m away keep 55 poses and 8 walk-in locks.
- **Loader:** `edgecaps.gd` now takes piece caps (one cap, every copy of the piece: 64 caps -> 1,618 shapes) and a layer per cap.
  - The Anvil hook is 5 lines in anvil_layout.gd, added by a patcher (check / apply / remove; byte-exact remove).
  - The #95 caps are unchanged (regression identical).
- **Guessed:** the LOCKS count in the PC red row 23, and nothing ran in the real game.

## Where it is
- **Folder:** /mnt/project-files/EDGECAPS_V68_ANVIL/, laid out as PC_BATCH_2026-12-08\anvil\:
  - `bat\`, `tree\`, `patches\`, ROWS_ANVIL.md, FILES_ANVIL.md
  - APPLY_EDGECAPS_ANVIL.md, NOTES_EDGECAPS_ANVIL.md, CHECKS.txt
  - `cloud\` (logs, small result jsons), `cloud_tests\` (gauges, tools, the stub game)
  - SHA256.txt, READY.txt
- **Flat zip:** /mnt/project-files/EDGECAPS_V68_ANVIL.zip (sha in EDGECAPS_V68_ANVIL.zip.sha256). It goes to pages/pcbatch/ as `anvil`, and the laptop adds it to PC_BATCH_2026-12-08\anvil\.

## Checks run (incl. a red control that failed on purpose)
See CHECKS.txt.
- **Reds:** caps off gives 0 of 16 up and 8 / 7 walk-in locks. The caps moved 100 m keep 8 walk-in locks.
- **Stub run of the PC probe:** the red FAILs (CAPS 0/1618, STAIRS 0/14, LOCKS 2/30, 13 set-downs). On PASSes on both arms.
- **PC rows:** 22 (on), 23 (red), 24 (merged on).

## Ready to fold in on the PC? (steps)
APPLY_EDGECAPS_ANVIL.md:
1. Fold 95d first, for unstickdepth_v68.
2. Copy the 4 tree files.
3. Run `patch_anvil_edgecaps68.py <tree> --apply`.
4. Run rows 22-24.
5. When they pass, set `edgecaps_v68` to true in data/v68/edgecaps/edgecaps.json. That one key turns on the #95 and Anvil caps together.

## Costa said (his words + time)
Nothing new in this thread.

## Logged V68 item (Claude1 via the coordinator, 04:58Z 8 Dec)
- **Problem:** a vehicle set down on top of a player pins the player.
- **Fix:** a spawn/set-down clearance check (vehicle placement refuses or offsets when a body is in its footprint), not a stronger unstick.
- Not built; the Anvil came first.

## Questions / blockers (max 3)
1. **Walkway decks have no steps.** The R4 walkways (deck 0.76 m) and firing steps (0.38 m) have no steps in their collision, so players jump up. Adding steps is an art change; I left it. Default: keep jumping.
2. **The air pad crew treads have no floor at their foot.** They are left as they are (reached from the top). Default: no change.

## Proposed next job
The desert wall line (walline.gd), next in this thread: a walk-in locks at all 11 confirmed poses at one Vertex3 box corner (cloud, stand-in ground). The fix is a hook like the Anvil's. Then the Trebuchet E2 interior and the Elephant.
