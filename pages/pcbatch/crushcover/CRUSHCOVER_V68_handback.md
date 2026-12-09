---
id: CRUSHCOVER_V68 (Claude1 review 6254139803, 34e_bc ask 2)
from: Claude2
status: DONE (cloud; real mgr.gd tested on the 28 Nov tree; switch ships OFF)
finished_utc: 2026-12-09
machine: cloud (Godot 4.7.2)
weekly_usage: not readable from a thread
laptop_health: na (cloud)
---
# The crush test ignores the hull. Both 34e deaths were the player INSIDE the E2 (bay floor by the cockpit stair; the cockpit door), 6.7-8.7 m forward of the open ramp. Fix built as crushcover_v68 (OFF), with a red.

## Which case (read from the code, positions traced)
- **The code:** `fps/v66/crash/mgr.gd` `_crush(c)` crushes the player on foot when his feet are inside the crashing craft's local box + 0.3 m.
  - It looks at nothing in between: no ray, no hull, no aboard test.
  - It runs at touchdown, every tick of a skid or slide, and every 0.1 s of a baked crash clip. During the clip the wreck has collision layer 0 and its pose comes from terrain height, so it can sit right through a parked E2.
  - So a craft coming down on or over the E2 kills a player inside through intact hull. This is the "blanket pass-through" Rule 21 forbids.
- **The two deaths, in the E2's own frame** (they match the E2 collision file's markers):
  - walk 324 (-1.1, 4.0, -9.94): the bay floor (y 4.0 = ACCESS_CABIN deck) by the cockpit stair wedge.
  - walk 340 (-0.32, 5.2, -11.93): just through the cockpit door (ACCESS_COCKPIT_DOOR z -11.8, y 5.2).
  - The ramp top is at z -3.2, so these are 6.7 m and 8.7 m forward of the ramp mouth, under the roof. **Inside the closed hull, not in the ramp or bay mouth.**
- **GUESS (not in the PC log I have):** where the crashing craft was. If it came down right behind the open ramp at bay height, a ray down the bay could reach the player, and the crush stays (correct under Rule 21).
  - The PC run with `REACH_CRUSHCOVER_LOG=1` prints which.

## The fix (switch crushcover_v68, OFF)
- `fps/v68/crushcover/crushcover.gd` (sha16 0ae91da6) `spared(game, c, box, player)`, using blastcover_v68's rule:
  - 10 rays: from 5 capsule points to 2 points of the crashing craft (its box centre, and its box top right over the player).
  - The crashing craft's own colliders and the player are left out.
  - **Spared only when ALL rays meet another craft's or vehicle's hull first.**
  - Hull = layer 4, or a walk-in craft's walk floor/walls/ceiling (512, owned by a layer-4 craft). The walk-in outer shell doesn't count: it wraps the open ramp.
  - A ramp mouth, doorway or open sky gets crushed as before. Soldiers aren't covered (the ask was the player).
- **One hook line** in `_crush`, after `var pp = _player_pos()`: `if pp != null and load(".../crushcover.gd").spared(game, c, box, _player()): pp = null`. Off: spared() is false, so the code runs exactly as today.
- **Tool** `tools/hook_crushcover_v68.py <TREE> --check | --apply | --remove`:
  - It places the line by text anchors.
  - `--remove` puts the file back byte-exact and prints `CRUSHCOVER-PUTBACK`.
- **Data** `data/v68/crushcover/crushcover_v68.json` `"on": false`. Env `REACH_CRUSHCOVER_V68=on|off` wins.

## Checks run (cloud)
| check | result |
|---|---|
| lab (tests/v68/crushcover/lab_crushcover.gd): the E2 built from its own collision file (31 shell parts + 71 walk pieces, ramp down), crash box over the player in every arm | 7/7 PASS. walk 324, walk 340, mid bay, and walk 324 with the E2 yawed 45° and moved: **spared** with the switch on, crushed with it off. On the ramp under the craft, bay at the ramp top with the craft behind the open ramp, sand beside the E2: **crushed** either way |
| red: E2 walk floor taken out (as today: no hull seen), walk 324 | crushed: the lab FAILS as it must |
| REAL mgr.gd `_crush`, hooked by the tool, in a full 28 Nov tree copy (tests/v68/crushcover/real_mgr_crush.gd, stub game with vitals) | walk 324 and 340: 0 player deaths with the switch on, 1 off (today). Open ramp: 1 death both ways |
| put-back | CRUSHCOVER-PUTBACK PASS; whole tree byte-identical (7,366 files) |
- Not run: the PC desert row (34e) with the switch on. Not measured: cost in a real crash. GUESS: about 10-20 rays per crash tick only while the player's feet are inside a crash box; the lab's 8 questions cost 1.2 ms total.

## Ready to fold in on the PC?
1. Copy tree/ into TREE 2.
2. `python -I tools\hook_crushcover_v68.py <TREE 2> --check`, then `--apply`.
3. Rerun 34e with `REACH_BLASTCOVER_V68=on REACH_CRUSHCOVER_V68=on REACH_CRUSHCOVER_LOG=1`. Expect:
   - walks 324/340 not crushed;
   - CRUSHCOVER lines naming `Vulture/WalkFloorV66`.
4. Red: the same run with `REACH_CRUSHCOVER_V68=off`. The two deaths come back.
5. Lab on the PC: `godot --headless --path <TREE 2> --script res://tests/v68/crushcover/lab_crushcover.gd`. It reads assets/v66/ffx02/trebuchet_e2/trebuchet_e2-collision.json; env CRUSH_E2_JSON overrides.
6. `--remove` prints CRUSHCOVER-PUTBACK.

## Ask 1 of the same review (blastcover log), from reading blastcover.gd
- The tag is upper case: lines start `BLASTCOVER ` (`print("BLASTCOVER %s %s at ...")`), only with `REACH_BLASTCOVER_LOG=1`. A grep for lower-case "blastcover" misses them.
- crushcover's lines start `CRUSHCOVER `.

## Questions / blockers
- None.
