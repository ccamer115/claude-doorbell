# E4 (REFILL 15): squadreturn_v70 + squadwatch_v70 together on a near-PC rig, respawn far from the landing (23:21Z 14 Dec, cloud)

## Result
- With the desert nav loaded (as on the PC), **no Marine fell in any of the 4 arms**, squadwatch on or off. squadwatch_v70 prevents nothing on the real nav.
  This settles Y6: remove squadwatch (diff Y6/squadwatch_REMOVE_on_main_9eafa8af.diff, sha 86e380a7; lands only with Costa's OK).
- squadreturn_v70 is what brings the squad back: the player really died at the landing and the game respawned him 6,031 m away;
  ON, all 4 Marines were 2-5 m from him 5 s later and stayed there for 95 s. OFF, they stayed 6,029-6,032 m away the whole 95 s
  (they did not even start walking: the DesWalk "blocked" count rose every sample).

| arm (REACH_SQUADRETURN_V70 / REACH_SQUADWATCH_V70) | fell (worst sample) | Marine distance at +95 s | returned | watched |
|---|---|---|---|---|
| on / on   | 0 | 2-5 m        | 4 | 4 |
| on / off  | 0 | 2-5 m        | 4 | 0 |
| off / on  | 0 | 6,029-6,032 m | 0 | 4 |
| off / off | 0 | 6,029-6,032 m | 0 | 0 |

Height above the ground under each Marine (dy) was 0.0 m in every sample of every arm (DesWalk worst_dy 0.12 m).

## Rig (closest to the PC the cloud gets)
- Main 9eafa8af (cloud commit 885048cc, tree ~/w/e4).
- The PC's live height: /mnt/project-files/PCIN_ridgefix_height_2m.zip.part01-04 (sha 5e9edd82).
- A fresh desert nav bake on it: `python3 -I tools/desert/bake_nav.py` (79 s; needs scipy). That gives "DESERTMAP: nav = desert walk grids" and DesWalk.is_desert(nav) = true.
  Earlier cloud rigs had no nav_*.bin, so the squad ran on the fallback nav in capsule mode and fell. **That was the whole squadwatch bug.**
- Still stand-ins: soldier and vehicle glbs (placeholders), no PC art.
- Real flow: survival desert (SURVIVAL_JOIN.bat env, no LAN), fly-in landing, the game's own squad (not gauge-made), then vitals.damage kills the player, then deathcam, reset_player and baserespawn put him at the base start.

## Files
- e4_gauge_tests_only_on_main_9eafa8af.diff (sha faa528da): tests/v70e4/run.sh + ri_e4.gd (test code only). It reads squadwatch stats, so it must be dropped together with the squadwatch removal.
- logs/: the 4 arms (E4 sample lines every 5 s).

## PC row (owed)
On the PC tree at 9eafa8af with the gauge diff applied, Git Bash: `GODOT=<godot exe> tests/v70e4/run.sh` four times, with the env pairs from the table above (about 5 min each).
- Expected: fell_worst 0 in all four; returned 4 and end_dmax <= 20 when squadreturn is on; end_dmax about 6,000 when it is off.
- If any arm shows fell > 0 with squadwatch off, keep squadwatch and do not land the removal.

## Side note
- With squadreturn off, a squad 6 km away in follow mode does not walk at all (blocked count grows). This is not a fall. It does mean squadreturn is the only thing that reunites the squad after a far respawn.
