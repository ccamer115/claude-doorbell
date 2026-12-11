# V69 BAYEXIT (bayexit_v69): get out INSIDE the Drawbridge bay and walk out the back ramp. 10 Dec 2026

Costa 10 Dec, V68_2 play: "when I got out of the drawbridge, it put me out to the outside of it, and same with all the troops ... when you get out, you want to be inside the vehicle, so you walk out from the back ramp." Thread "Exit inside the Drawbridge bay". Fiction: a video game.

## Cause (cloud probe, V68 fold2 desert + flyin_v69, V68_PLAY env)
- **Player:** the bay exit (`fps/v66/bfflight/walkin.gd exit_pose`, bfwalkin_v66) only runs for a craft in `flight_state == "parked"`. A real landing leaves the Drawbridge in `"flight"`: `stop()` parks it only when all 4 gear rays hit, and the Air Pad reads 3. So possession fell back to the ring round the hull: the player stood on the sand 13 m off the nose. (Craft forced "parked", as the old flyin gauge did: the player already stood in the bay.)
- **Squad at the fly-in hand-over:** `squad_v58.spawn_squad` rings them round the player and `nav.nearest_free` pushes each one off the hull's footprint: all four on the sand, under/beside the hull.
- **Marines leaving seats** (`crew_v58._unseat`): set down at the seat's boarding point (the ramp's foot, outside), then nav-pushed.

## What it does (switch ON)
For a walk-in craft (the D77 Drawbridge's bay walk floor) resting on its gear (>= 2 gear rays, under 1.5 m/s real speed):
- **Player:** the pilot stands up at the front of the bay (walkin's own point), a passenger in the aisle beside his seat, on the walk floor, aboard. He walks out down the ramp.
- **Marines leaving a seat** (squad exit after you, swap, any `_unseat`): stand in the aisle beside their seat, aboard, and walk the aisle aft, down the ramp, to 4 m past the toe (spread across). Then their brain takes over again (IDLE, post where they stopped; the squad's follow does the rest).
- **Squad made at the fly-in hand-over:** spawns in the aisle behind the player, then the same walk out.
- The walk uses the soldier's own legs (move_goal, gravity, move_and_slide on the walk floor). The desert floor walk is switched to the capsule for it and takes him back by itself on open ground. The walk is dropped if he dies or the craft lifts off / moves 2 m.
- Anything else (in the air, moving, no walk floor, switch off) = the exit before, untouched. OFF = V68 to the byte.

## Files
`tools/patch_bayexit_v69.py <tree> [--check] [--revert]`: 6 insert-only hooks, idempotent, keeps each file's line endings (squad_v58.gd is CRLF); `--revert` is byte-identical (checked).
1. `fps/systems/possession.gd` exit_vehicle: `BayExit.player_pose` before walkin's exit_pose.
2. `fps/v58/crew_v58.gd` _unseat: `BayExit.after_unseat` before the crew_leave emit.
3-4. `fps/merge02/soldier.gd`: a preload const + in tick() after the brain: `if BayExitV69.n_active > 0: BayExitV69.steer(self, dt)` (one int compare per soldier tick when nobody walks).
5-6. `fps/v58/squad_v58.gd` spawn_squad: bay spots behind the player, and after_spawn.
New: `data/v69/bayexit.json` (switch `bayexit_v69` false + numbers), `fps/v69/bayexit/bayexit.gd`, `tests/v69bayexit/ri_bayexit.gd`. Env `REACH_BAYEXIT_V69=on|off` wins; reds `REACH_BAYEXIT_CONTROL`.
Needs `flyin_v69` applied first for the gauge (it uses the fly-in craft and hand-over).

## Cloud gauge (V68 fold2 + flyin_v69 v1.1, V68_PLAY env, Godot 4.7.2 headless) = 7 of 7 as wanted
`godot --headless --fixed-fps 60 --path . --script res://tests/v69bayexit/ri_bayexit.gd -- --row=full|parked [--control=off|noplayer|nospawn|nocrew|nowalk]`
- **full PASS:** touchdown left "flight" (supports 3). A: player stands in the bay (-0.0, 1.72, -8.5 craft m; floor 1.72). B: squad 4 of 4 in the bay. C: all four down the ramp, behind the toe, in 8.4 s. D: the player walks aft 7 s to (0, 0.10, 5.3), on the ground past the toe (3.52). E: four seated in troop seats + player in the pilot seat, real E: 4 of 4 set down in the bay, all out the back in 11.0 s.
- **parked PASS** (A-C).
- **Reds all FAIL:** off (player 13 m off the nose, squad on the sand), noplayer, nospawn, nocrew (Marines set down at the ramp's foot outside), nowalk (they stand in the bay).
- Results: `RESULTS_CLOUD_2026-12-10.txt`. The gauge runs in QA mode, so the player's walk (D) uses `game.test_command` "move" back; E is a real key.

## PC rows owed (timing and the eye on INSTALLATION-00)
- P1 `--check`, apply on the current V68_2/V69 tree after flyin_v69. Import pass. Confirm `data/v69/bayexit.json` is in the pck.
- P2 the 7 gauge rows above with the V68_2 PLAY.bat env (crushcover, parkhold, aboardcrush, unstickexc ON where the tree has them). Verdicts must match. Watch the interactions: UNSTICKEXC (the Marines now hold collision exceptions with the shell while aboard: unstick must not count them inside), E2HOLD/PARKHOLD/CRUSHCOVER/ABOARDCRUSH (bodies aboard a parked craft).
- P3 frame time: survival + fly-in with bayexit ON vs OFF, 60 s from menu close, with a control arm in the same hold (bench drift rule). The soldier hook is one int compare when nobody walks.
- P4 Costa: `REACH_BAYEXIT_V69=on` in PLAY.bat. Land the Drawbridge, E out: you stand in the bay, the squad walks out the ramp ahead of you.

## Known gaps / guesses
- Numbers are guesses (walk 2.8 m/s, 4 m past the toe, aisle step 0.6 m); `data/v69/bayexit.json`.
- Seen in the cloud, not mine to fix here: once their walk ends, the squad follows the player and walks UNDER the parked hull back toward him (floor-walk soldiers cross the craft's footprint). Worth a look if Costa sees Marines clipping under the Drawbridge.
- Only walk-in craft with a bay walk floor (the D77 Drawbridge today). Other dropships keep their old exits.
