# BLASTCOVER_V68: no blast splash through a vehicle or craft hull (Claude2, 9 Dec 2026)
Fiction: a video game. Costa's go via Claude1 review 6252681704 (01:38Z: build now, don't wait for 34e/34u); limits from 6252631685 (Rule 21).

## What it does
A blast hurts the player on foot only along a path that does not pass through a hull. Four splash paths ask first (one hook line each):
| path | file | player damage line |
|---|---|---|
| bomb | fps/v67/survival/surv.gd _burst | "Dragonfly bomb" |
| shell | fps/v58/crew_v58.gd _splash | "Shell" / "Plasma mortar" (Amalgam crews, the Titan Beetle's guns) |
| grenade | fps/v58/foefire_v58.gd _explode | "Plasma grenade" |
| vehicle | fps/v58/vehdmg_v58.gd _blast | "Vehicle explosion" (the throw too) |
The hook turns the line `if <distance test>:` above the player's damage call into `if <distance test> and not ...blastcover.gd").blocked(game, blast, player, "<path>"):`.
Nothing else in those files changes: soldiers, vehicles and craft in the blast take it as before.

The test (fps/v68/blastcover/blastcover.gd): rays from 5 points of the player's capsule (centre, top and bottom sphere centres, two points to either
side across the line to the blast) to 2 points of the blast (its centre and 1.0 m above it, `blast_up_m`). Each ray uses layers 4 and 512 only.
The player is spared only when EVERY ray meets a hull first. One clear ray = the full damage, the same number as before (no partial share).
- Layer 4 (vehicles, craft, turret stations) is a hull. The exception is the outer shell of a walk-in craft (one with a WalkFloorV66 child): that shell
  is a coarse convex wrap over the cabin AND the ramp opening, so its walk floor (walls, floor, ceiling, ramp) stands for the hull.
- Layer 512 (walk-only) is a hull only when a vehicle or craft owns it (a walk-in craft's walk floor, edgecaps_v68 vehicle caps). World walk caps
  (Anvil, #95) are not hulls.
- Anything else (ground, buildings, soldiers) is not a hull.

## Rule 21, point by point (measured in the cloud, bare E2 stand-in, real walk floor, real splash code, real vitals)
- Blocks only along paths THROUGH the hull: closed-hull arms (cockpit side, nose, under the floor; bay side wall, roof) take 0 damage. All 4 paths: 5/5 arms.
- Never blanket immunity: nothing reads seats, aboard or possession. A seated player is untouched: those paths only hurt a player on foot, and
  vehicle damage to the crew is unchanged.
- The hull still takes the damage: the hook only guards the player's line. VehDmg.splash / AirDmg run as before. The desert row prints the craft's own
  hit points lost per blast (the cloud stand-in has none).
- Door or ramp open with the player in the doorway, or in line with the opening, MUST hurt: arms inline_near, inline_far (bay, blast out past the ramp),
  doorway_behind, doorway_side, doorway_ground (a bomb on the ground beside the ramp, below its edge), doorway_inside. All hurt, with the same damage as
  before, on every in-range path.
- Near miss outside: hurt, the same damage as before.
- Red, switch off: the closed arms are hurt through the hull (0/5 blocked). FAIL as it should.
- Switch with a put-back: blastcover_v68 (data "on": false; env REACH_BLASTCOVER_V68=on|off wins). Off: blocked() returns false and every path is
  exactly as before. Put-back: hook tool --remove gives byte-identical files (sha MATCHES the pre-apply sha). Every blast's damage with the hooks
  out = the damage with the switch off (COMPARE SAME, 13 arms).

## Reds
- bc52: switch off. FAIL, closed arms 0/5 blocked.
- bc53: REACH_BLASTCOVER_CONTROL=shellhull counts the walk-in shell as hull. FAIL: the opening arms are hurt only 3/7; inline_near, inline_far,
  doorway_ground and doorway_inside are wrongly blocked. This proves why the shell is skipped.
- bc57: hooks taken out. FAIL, HOOKS 0/4, closed 0/5. Damage equals bc52 (switch off).

## Measured vs guessed
- Measured (cloud): every number in cloud/logs. Lab tree = the 1 Dec master (J127_master_src_1b/1c) + the V67S3 survival package + the E2 bare stand-in
  files + this package. The 4 game files load and run with the hooks. The cost is about 100 us per question, headless (10 rays worst case). It is asked
  only when the player is inside a blast's radius, so nothing runs every frame.
- Elephant (land vehicle, layer 4, no walk floor), lab only (cloud/logs/lab_elephant_blocked.log, blocked() alone on the stand-in with caps):
  - blocked: bay side walls (both sides), the front wall;
  - hurt: overhead (open top), behind the open rear, near miss;
  - a player outside on the ground with the Elephant between them and the blast at z 0: hurt (a ray gets under or through a gap between the track pieces).
- GUESS until the PC runs it: the V68 tree's versions of the 4 files. The hook tool finds each site by the exact damage line and the if line above it.
  If either changed, it prints BAD for that site and changes NOTHING. The desert row calls surv._burst, crew_v58._splash, foefire _explode and
  vehdmg _blast by name; a path the game lacks prints VOID.

## 34e / 34u (the death camera question)
Not landed when this shipped (Costa's go: build now). When they land:
- If 34e's DEATH lines name "Dragonfly bomb", "Shell", "Plasma mortar", "Plasma grenade" or "Vehicle explosion", that death is a path blastcover covers.
  Rerun 34e with REACH_BLASTCOVER_V68=on to see the hold go away.
- If they name "Plasma" or "Rifle fire", that is direct fire (merge02 director), NOT splash; blastcover does not change it.
- 34u (death camera off) says whether the hold is the 7 s camera; blastcover does not change that.

## Findings (not built)
- A player in the doorway with the blast behind the ramp's side wall (walk wall x +-1.6, y 3.8-5.6, along the ramp) is blocked by that wall: printed
  as an INFO arm, not in the verdict. It is a real path through the hull. Say if the doorway should always count as open.
- Collision does not shut the ramp in flight: the walk floor's ramp slab stays as in the collision file; only the model animates (aboard.gd, code
  read). So in flight, blasts behind the craft still reach a player in line with the opening: more damage, never less. Not measured in flight.
- Bombs fall through craft and burst at the terrain + 0.5 m (surv.gd _tick_bombs). A bomb that "hits" a landed craft's roof bursts on the ground
  under it, and the floor then blocks it. Code read.
- Direct rounds: the walk-in craft's outer shell stops "every shot" (craftw1 loader.gd comment). That shell also wraps the ramp opening, so rounds
  may not reach a player standing in the opening. Not measured, not in this switch (a possible V69 item: shots through openings).
- Not hooked: the player's own grenade (arms_v58, "Own ... grenade"), hard landing, crushed by a craft, electrical. Cover from world geometry
  (buildings, walls) is not part of this switch.
