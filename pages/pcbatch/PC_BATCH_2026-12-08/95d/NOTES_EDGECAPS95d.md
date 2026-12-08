# NOTES EDGECAPS_V68 #95d (cloud, 8 Dec 2026). Fiction: a video game.

## The finding (Claude1 asked: are the 111 set-downs the probe or the game?)
- They are the game's own `unstick_v61`. The cloud walks run the same rule, and since 95d they run the real `fps/v61/veh/unstick.gd` itself (ptick.gd, PT_REAL=1).
- `edgecaps` moves nobody: `fps/v68/edgecaps/edgecaps.gd` only adds static shapes.
- **Why unstick fired:** it decides "inside a wall" with a margin-0 overlap test of the full capsule. Godot leaves a capsule that pushes into a wall or a low edge overlapping it by under 5 mm. So "leaning on a wall" read as "inside", and after 20 pushed frames the player was set down 5 cm. Shrinking the test capsule by 5 mm removes every one of these at the site and in the lab (measured below).
- **Why the 95c caps raised it from 6 to 111:** 95c let standing players climb the ramp's +x side, so they reached the bay mouth's hull edge (1.94 m) and the rear hinge (1.64-1.97 m) and pushed into them. 20 standing lines got in only through repeated 5 cm hops (53 of 63 with the hops, 33 of 63 without).

## Measured (cloud, Godot 4.7.2, the real unstick.gd with the cloud test copy of data/v61/veh.json)
| run | 95d (unstickdepth on) | red (REACH_UNSTICKDEPTH_V68=off = V61) |
|---|---|---|
| WALK95 standing, 63 lines x -2.5..+0.6 | **0 set-downs**; 33/63 in and out; 1 pinch tick (a single tick of overlap over 5 mm, never 20 in a row) | 84 set-downs; 53/63 in |
| WALK95 crouched | 0; 63/63 in and out | 0; 63/63 |
| FAN95 standing / crouched (225 walks each) | 0 / 0; back 190 / 194 (same as 95c) | 6 / 0 |
| REACH95 standing / crouched (414 / 420 spots) | 0 / 0; 0 traps | 13 / 9 |
| lab, plain trimesh wall, standing, straight in | 0 (all slopes, 0/20/45 deg approach) | 2 set-downs on flat, 1 on 30 and 38 deg slopes |
| no caps at all, standing walks | - | 0 (standing walkers never reach the low hull) |

- **Excluded from the counts:** walk95 starts each line at hull z -13, under the tail chunk. There a standing capsule starts inside the hull, which no player can do. Its 6 set-downs are counted apart (`start_*`) in every run, on and off.
- **Mirror vs real code:** the walk95 mirror of unstick gave 105 with the switch off, the real code 84. The real code steps out further when pushed back into the same spot within 1.5 s.

## The rescue (condition 1)
- **Labs:** I could not make the HUNT-A1 pin in the cloud. A capsule 1-10 cm inside a block's corner (box, trimesh, one mesh with the floor) and plates and boxes 5-50 cm into it are all undone by Godot's own recovery, with no unstick. So the real rescue can only be shown on the r7 hangar: rows 18/19.
- **A vehicle set down ON TOP of the player** (underside 1.5-1.8 m over the feet; `lidlab.gd`) pins the player: 11 of 12 poses stay inside.
  - The player is pressed about 19 cm into the floor, so unstick's level ring search finds no free spot.
  - The old unstick never freed this either, with the switch on or off: 11 of 12 in every arm.
  - Row 18's DEEP LID line therefore checks "no worse than V61", not "freed".
  - Freeing it would need a ring search that also looks up. That is a separate change; I did not make it.
- **A capsule squeezed between a wall and a parked vehicle, gap under 0.7 m** (`squeezelab.gd`): pinned and not on a floor, so unstick never runs, before or after.
- **The PC probe** was run end to end on a cloud stub world (stub player = the controller's tick + the real unstick hook; stub r7 = a low lid at spot A), with no script errors:
  - On: A PINNED / NOT RESCUED (the lid case above), B void, DEEP SIDE and LID `OK (v68 >= v61)`, verdict FAIL.
  - Red: the same lines with unstick off.
  - So rows 18/19 on the real r7 are the first real test of the rescue.

## Not measured (guessed)
- **In-game counts** (rows 16, 17, 20, 21): the cloud has no desert game. I expect row 16 to give 0 and row 17 more than 0, as in the cloud twin.
- **Firebase walk:** expected ON far below OFF. A guess: the Anvil's walls are trimesh chunks (`anvilcollmerge_v67`) or art boxes, and in the lab a plain trimesh wall taken head-on gave V61 2 set-downs and 95d 0.
- **Frame cost:** one extra shape query, only when the 20-frame stuck test already found an overlap. Not measured; it runs at most once per 20 stuck frames.
