# SHELLOPEN_V68: notes (measured vs guessed)
Claude2, 9 Dec 2026. Fiction: a video game. Claude1 6252882643 (01:59Z): "a walk-in shell stopping direct rounds in the ramp opening would be an
INVISIBLE WALL ... probe ... if confirmed, trim the shell to the drawn opening behind shellopen_v68, with reds and put-back, and re-run 34e/E2 walk rows."

## a) The finding is real (measured, cloud bare, the E2 collision file 69eb44ca on the parked stand-in, real rifle / plasma masks)
- The Trebuchet E2's shell (the collision file's convex "parts", layer 4) wraps the open ramp mouth, the space under the tail above the lowered
  ramp and the troop bay. Walkers pass it (aboard.gd's collision exception); rounds do not.
- Lines that clear the drawn model by 4 cm or more ("c" lines, from the model posed ramp-down, RAMP_OPEN + GEAR_DEPLOY last key):
  - player in the ramp mouth, rifle and plasma from outside: 781 of 874 reach the player; 89 stopped by the shell in the opening.
  - player in the bay: 0 of 22 reach the player (all 22 stopped by the shell).
  - the player's own rounds out of the ramp: mouth 525 of 574 get out, bay 0 of 11.

## b) The fix (switch shellopen_v68, data off; env REACH_SHELLOPEN_V68=on|off)
- fps/v68/shellopen/shellopen.gd + 1 hook line in fps/v66/craftw1/aboard.gd's ramp toggle (tools/hook_shellopen_v68.py --check/--apply/--remove).
- Ramp down: the shut-ramp part (part 4) is switched off and 6 parts that wrap the opening (7, 8, 10, 11, 14, 15) are swapped for 64 convex pieces
  = each part minus the drawn doorway tunnel (x +-1.55 from 2 cm under the ramp's top up to y 6.05, z -3.05..1.26), the header under the doorway's
  back wall (to y 4.82), the space under the tail (to y 4.90, z 1.48..8.92) and the bay inside (benches, wall rail, front step kept clear). Every
  cut sits 2-5 cm inside the drawn faces (data/v68/shellopen/vulture_e2_open_v68.json, built by cloud/lab/make_shellopen.py from 69eb44ca).
- Ramp up: the original parts come back.
- Timing: both ways the change comes at the ramp clip's midpoint (RAMP_OPEN 1.54 s, measured from the glb -> 0.77 s), when the drawn
  ramp plate is half way; a newer ramp move cancels a pending change. No clip (the lab stand-in): at once.
- Each piece keeps its part's damage zone (dmgzone_v66). Walking is untouched (same layer 4; aboard walkers already pass the shell).
- Guard: each listed part must match the file (point count + bounds within 2 mm), else nothing changes and one warning prints (REFUSE line).
- Cost: built once per craft (64 shapes), then shapes switched on/off per ramp move; nothing per frame.

## c) Measured with the fix (cloud bare, --fixed-fps 60)
- on PASS: mouth rifle 870/874, plasma 870/874 (opening 0, other shell 4 each), mouth out 574/574; bay rifle 22/22, plasma 22/22, out 11/11;
  NEW HOLES 0 (no line that the drawn hull blocks gets through that did not before: drawn-hull lines that reach the player 65 of 1448 shut and open,
  bay 0 of 641 both); RAMP UP = SHUT on 135 of 135 pose rows; REFUSE ok; TIMING ok (a stand-in 1.54 s clip: still shut / open at 0.5 s,
  changed at 1.0 s, both ways; down then up 0.3 s later: still shut at 1.2 s). yaw 45 + moved (12, -7) PASS, same numbers.
- Reds: switch off FAIL (= the shut numbers above); hook line removed FAIL (HOOK absent); put-back (--remove) byte-exact (sha before = after);
  lab red for TIMING (the midpoint wait taken out: changes at once) FAIL.
- E2 walking with the shell cut (probe_e2_68.gd bare; a lab-only line in the stand-in cuts it at load, printed "shell cut open true (pieces 64)"): PASS, WALK 110/110, ROUTES 23/23 standing and crouched, LOCK 0,
  SWEEP 0 of 964, JAMB34C 0 of 81, set-downs 0: identical to the shell shut (cloud/logs/e2_walk_shell_shut.log vs _open.log).
- Desert: not measurable in the cloud (this tree's parked Vulture has no ramp clip, so the game never lowers its ramp; the probe prints VOID and
  says so). On the PC, so55 / so56 / 34s run the real game: the game's own hook must open the shell when the ramp goes down.

## d) Findings (not fixed here; numbers measured, causes read from the files)
1. OTHER SHELL: parts 22 / 23 (the side pods' wraps) fill open air under the engine pods: 4 rifle + 4 plasma lines from the rear quarters
   (x +-15, y 5, z 30, aimed at the mouth) stop at (+-3.71, 4.03, 8.54) and (+-3.72, 3.82, 8.23) where the drawn model is clear.
   Same trim pattern would fix them; outside the ramp opening, so left for Claude1's call.
2. The lowered ramp plate has no shot collider: with the ramp down, part 4 (the shut ramp) is off and the drawn ramp plate itself stops nothing
   (rounds from below the ramp pass through it; the "drawn-hull lines that reach the player", 65 of 1448 shut and open alike, are where
   the drawn model blocks and no collider does: this plate and finding 3, not split per cause).
3. Thin fittings (light rails, the strip at y 4.78, z 0.8-1.1) have no collider: counted as non-blocking in the truth file.
4. The E2 model has two ghost quads at the ramp top: A at z -3.0 (inside the vulfix box) and B at z -2.785 (not in it). vulmodel strips by
   the mesh name "AIRFRAME_Service_olive", and the E2's mesh is "AIRFRAME", so neither is stripped. Visible only, no collider.
5. Timing: with the change at the clip's midpoint, for up to 0.77 s per ramp move a round can still pass the half-raised plate (closing) or
   stop at the half-open mouth (opening). Following the plate exactly would need a collider moving with the ramp (not done here).

## e) Blastcover probe b (Claude1 6252882643 point 1: the INFO arm made a visible PASS line)
tests/v68/blastcover/probe_blastcover_68.gd b: the doorway arm with the blast behind the ramp's side wall is now gated: "doorway, blast behind
side wall: blocked by drawn wall". On PASS CLOSED HULL blocked 6/6 (was 5/5), openings + near miss 7/7. Reds: off 0/6 (doorway_wall FAILs too),
shellhull 3/7. yaw 45 PASS. No doorway special case; geometry decides. blastcover.gd itself is unchanged (030c1ac1).
