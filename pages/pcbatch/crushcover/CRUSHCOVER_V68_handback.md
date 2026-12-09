---
id: CRUSHCOVER_V68 (Claude1 review 6254139803, 34e_bc ask 2; fix for Claude1's 05:02Z checks in the same zip, allowed by Claude1)
from: Claude2
status: DONE (cloud; real mgr.gd tested on the 28 Nov tree; switch ships OFF)
finished_utc: 2026-12-09T05:15Z
machine: cloud (Godot 4.7.2)
weekly_usage: not readable from a thread
laptop_health: na (cloud)
---
# The crush test ignores the hull. Both 34e deaths were the player INSIDE the E2. crushcover_v68 (OFF) now counts only drawn, damageable hull (layer 4, the E2 shell in shellopen_v68's cut form). It never counts walk-only layer 512.

## Claude1 05:02Z check 1 (layer 512): it did use 512. Now fixed in this zip.
- **The first cut (sha16 0ae91da6) used layer 512.** Its rays had mask 4|512. It counted the E2's WalkFloorV66 pieces as hull, and skipped the E2's outer shell.
- **Now (crushcover.gd sha16 e48de970):**
  - The ray mask is layer 4 only. Layer 512 is never looked at.
  - A walk-in craft's outer shell (a layer-4 body with a WalkFloorV66 child) counts only when it carries shellopen_v68's state (meta "shellopen_v68"), so only in shellopen's drawn form:
    - ramp down: the shell is cut to the drawn opening, plus the ADD1 pods and ramp plate;
    - ramp up: the whole closed shell.
  - Without shellopen_v68, the walk-in shell is not counted, so that craft shields nobody and the player is crushed as today.
  - `hit_from_inside = true`: a capsule point inside a drawn hull solid counts as behind that hull. This covers the E2 cockpit, which shellopen leaves uncut (a standing capsule's head at walk 340 is inside part 7), and the bay with the ramp up.
- **New red `REACH_CRUSHCOVER_CONTROL=walk512`** (lab only) runs the rejected rule, with the walk floor counted. It FAILS 3 arms:
  - a walk-only plate (layer 512 alone, nothing drawn) over a player on sand. It is spared, and must be crushed.
  - walk 324 with shellopen off. It is spared, and must be crushed.
  - the ramp under the drawn tail. It is crushed, and the drawn tail roof should spare it.
- **MEASURED (scratch search, 11,600 player/craft spots around the real E2):** with the shell cut, the walk-floor rule and the drawn-shell rule gave the same answer at every spot. On the E2 the walk floor sits just inside the drawn shell. The difference shows only where 512 has no drawn hull around it, or where shellopen is off.

## APPLY dependency (coordinator 05:04Z)
- **crushcover_v68 needs shellopen_v68 (+ADD1) ON** to spare anyone inside an E2, the same as BLASTCOVER ADD1.
  - With shellopen off, the E2 spares nobody: the code runs as today for the E2. That is safe, but it doesn't fix the 34e deaths.
- The lab and the real-mgr test use the REAL shellopen.gd + vulture_e2_open_v68.json from SHELLOPEN_V68_ADD1. They are copied in for the test only and are not shipped here.

## Which case (read from the code, positions traced; unchanged)
- `fps/v66/crash/mgr.gd` `_crush(c)` crushes the player on foot when his feet are inside the crashing craft's local box + 0.3 m.
  - It looks at nothing in between.
  - During a baked crash clip the wreck has collision layer 0, and its pose comes from terrain height.
- The two deaths, in the E2's frame:
  - walk 324 (-1.1, 4.0, -9.94): the bay floor by the cockpit stair.
  - walk 340 (-0.32, 5.2, -11.93): the cockpit door.
  - Both are 6.7 and 8.7 m forward of the ramp top (z -3.2). Both are inside the closed hull.

## Note for V69 (Claude1 05:02Z check 2): the wreck itself is a visible clip
- A baked crash clip that sits through a parked E2 is itself a visible clip, even when crushcover spares the player.
  - The clip runs on collision layer 0, and its pose comes from terrain height, so nothing stops it at the E2's hull.
- Positions, E2 frame (front -Z):
  - walk 324 (-1.1, 4.0, -9.94), bay floor by the cockpit stair;
  - walk 340 (-0.32, 5.2, -11.93), cockpit door.
  - The PC's 34e log should give the crashing craft's position for each death (`REACH_CRUSHCOVER_LOG=1`).
- V69 options:
  - clips test for parked craft before playing (skip, or end early at first hull contact);
  - or the wreck breaks on the E2's roof (a staged pre-broken piece).
  - No runtime physics (Rule 4).

## The fix (switch crushcover_v68, OFF)
- `spared(game, c, box, player)` casts 10 rays: from 5 capsule points to 2 points of the crashing craft (its box centre, and its box top right over the player).
  - The crashing craft's own colliders and the player are left out.
  - The player is spared only when ALL 10 rays meet drawn hull first.
  - A ramp mouth, doorway or open sky gets crushed as before.
  - Soldiers are not covered.
- **One hook line** in `_crush`, after `var pp = _player_pos()` (tools/hook_crushcover_v68.py, unchanged, sha f063e2a2).
- **Data:** `data/v68/crushcover/crushcover_v68.json` `"on": false`. Env `REACH_CRUSHCOVER_V68=on|off`. Log: `REACH_CRUSHCOVER_LOG=1`, with the tag `CRUSHCOVER`.
  - Each log line names the hit piece, for example `Vulture:ShellOpenV68_7_22`.

## Checks run (cloud)
| check | result |
|---|---|
| lab: E2 built from its collision file (69eb44ca), then cut by the real shellopen.gd + ADD1 data. 12 arms (logs/lab_crushcover.log) | 12/12 PASS. **Spared:** walk 324, walk 340, mid bay, walk 324 yawed 45° and moved, walk 324 with the ramp up, and the player on the ramp under the drawn tail with the craft on the tail (rays hit ShellOpenV68_8_3, the tail roof y 4.9-6.05 m). **Crushed:** on the ramp and at the ramp top with the craft low behind the ramp mouth, sand behind the tail, sand beside the E2, walk 324 with shellopen off, sand under a walk-only plate |
| red walk512 (512 counted) | 3 arms fail: the lab FAILS as it must |
| red: E2 drawn shell taken off (layer 0), walk 324 | crushed: the lab FAILS as it must |
| REAL mgr.gd `_crush`, hooked, full 28 Nov tree copy + real shellopen, ramp down (logs/realmgr_28nov.log) | walk 324 / 340: 0 deaths on, 1 off. Ramp mouth with the craft low behind: 1 death both ways |
| put-back (logs/putback_tree_compare.log) | CRUSHCOVER-PUTBACK PASS; tree byte-identical (7,366 files; Godot's own .uid/.import side files from the run deleted first) |
- **Lab change:** the first cut's two ramp arms expected "crushed" with the craft over the tail. The drawn tail roof covers the whole lowered ramp (y 4.9-6.05 m, z 1.3-16.2), so a player on the ramp is under drawn hull from above. That arm is now "spared". The open cases now put the craft low behind the ramp mouth, where a ray gets out under the tail lip (y 4.07 m).
- **Not run:** the PC desert row (34e).
- **Cost (MEASURED, lab):** 25 questions, 204 rays, 2.6 ms total, about 0.1 ms per question. It only runs while the player's feet are inside a crash box.

## Ready to fold in on the PC?
1. SHELLOPEN_V68 + ADD1 are in TREE 2 and ON (`REACH_SHELLOPEN_V68=on`).
2. Copy tree/ into TREE 2. Run `python -I tools\hook_crushcover_v68.py <TREE 2> --check`, then `--apply`.
3. Rerun 34e with `REACH_SHELLOPEN_V68=on REACH_BLASTCOVER_V68=on REACH_CRUSHCOVER_V68=on REACH_CRUSHCOVER_LOG=1`. Expect:
   - walks 324/340 are not crushed;
   - CRUSHCOVER lines name `Vulture:ShellOpenV68_*` or a Vulture shell part, never `WalkFloorV66`.
4. Red: the same run with `REACH_CRUSHCOVER_V68=off`. The two deaths come back.
5. Lab: `godot --headless --path <TREE 2> --script res://tests/v68/crushcover/lab_crushcover.gd`. It needs shellopen.gd + its data in the tree. Env CRUSH_E2_JSON overrides the collision file path.
6. `--remove` prints CRUSHCOVER-PUTBACK.

## Ask 1 of the same review (blastcover log)
- Lines start with upper case `BLASTCOVER ` (only with `REACH_BLASTCOVER_LOG=1`). crushcover's lines start with `CRUSHCOVER `.

## Questions / blockers
- None. The V69 wreck clip is a note only.
