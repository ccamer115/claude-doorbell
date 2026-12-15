# squadhold_v70 (Costa 23:20Z 14 Dec): a surviving squad holds position, and a notice says it is alive. squadreturn_v70 removed. (23:41Z, cloud)

Costa (23:20Z, his words): "No, if your squad survives and you die, I think they should hold position. But you should get some sort of notification like, oh, your squad is still alive."

## Diff
- **squadhold_v70_on_main_9eafa8af.diff** (sha256 45d008d4), on PC main 9eafa8af (cloud commit 885048cc to 0b53ee76).
  - Adds fps/v70/squadhold/squadhold.gd, data/v70/squadhold.json (flag ON, rejoin_m 30) and tests/v70squadhold/ (run.sh + ri_squadhold.gd).
  - Adds one hook line each in squad_v58.gd tick (it replaces the squadreturn line), desert tacmap.gd _draw (2D) and tacmap3d.gd _draw_overlay (3D).
  - Swaps the swreg entry and the switch-doc row from squadreturn to squadhold.
  - **Removes squadreturn_v70**: fps/v70/squadreturn, tests/v70squadreturn, data/v70/squadreturn.json.
- PLAY_SAFE: add `set REACH_SQUADHOLD_V70=off` and drop `set REACH_SQUADRETURN_V70=off`.
- swdoc: it was already RED (stale) on 9eafa8af before this change. Run `swdoc.py write` with the stack.

## Behaviour
- **The moment the player dies with Marines alive**, a following squad gets the squad's own Guard order at its centre. They hold and fight there, with no run-back and no teleport. A squad already on Guard keeps its point, and a squad handed to the commander stays his.
- **The notice:** while the squad lives and he is away from it, the HUD shows the banner "Your squad is still alive · 6.0 km", plus a "SQUAD 6.0 km" marker over the squad (pinned to the screen edge when behind him) and a green ring with the distance on the desert map, both 2D and 3D.
- **It clears when:**
  - he comes within 30 m of a living Marine (the squad follows him again);
  - he orders the squad himself from the menu (Follow, or a new Guard point);
  - the squad dies.
- **Owner-only:** it acts on the local player's own squad (squad_v58 on his machine). It sends no net message and changes no command path, so netauth2 squadowner_v70 is untouched.
- **squadwatch:** it ran ON during the gauge and both coexist. Per E4, squadwatch removal is still recommended (see below).

## Gauge: tests/v70squadhold/run.sh
The rig was the near-PC cloud rig: live ridgefix height plus a fresh desert nav bake ("nav is desert true"), the game's own squad, and a real death through vitals.damage with the game's respawn 6,031 m away. It needs data/v66/desert/nav_*.bin. Results:

| row | ON (logs/gauge_on.txt) | red REACH_SQUADHOLD_V70=off (logs/gauge_red_off.txt) |
|---|---|---|
| H1 hold: squad on Guard, every Marine within 15 m of its death-time spot for 20 s, more than 1 km from him | PASS (worst move 0.0 m, 6,032 m away) | FAIL (mode follow) |
| H2 notice "Your squad is still alive" within 50 m of the true distance; desert map opened 2D + 3D | PASS ("6.0 km", 6,030 vs 6,030 m) | FAIL (no notice) |
| H3 he comes within 12 m: notice clears, squad follows | PASS | PASS (nothing to clear) |
| H4 dies again with the squad alive (notice back), squad killed (clears), dies again (no notice) | PASS | FAIL (no notice on the second death) |
| script errors in squadhold or tacmap | 0 | 0 |

Honest note on H1's red: in this rig a squad left following a player 6 km away does not walk anyway (E4, the DesWalk blocked count rises). So the red fails H1 on the squad mode (follow, not hold), not on distance moved. On the PC a following squad may walk back, which is exactly what squadhold stops.

## squadwatch on top
- **Y6/squadwatch_REMOVE_on_squadhold_45d008d4.diff** (sha256 0a2ef040) removes squadwatch_v70 on top of this diff. It supersedes the earlier 86e380a7, which no longer applies once squadreturn is gone.
- The evidence is E4 (QUEUE_NEXT/E4): 0 falls in all 4 arms on the desert nav.
- It removes code, so it lands with Costa's OK.

## PC rows owed
1. `tests/v70squadhold/run.sh` ON 4/4, and the red with REACH_SQUADHOLD_V70=off.
2. A look at the banner and marker on screen. Headless runs have no camera, so the on-screen marker position is not checked in the cloud. The banner text and the map draws are checked.
