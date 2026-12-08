# EDGECAPS_V68 WALLS_b: the wall line on the Rim v4 ground (the demo ground), and which ground every earlier result used

Fiction: a video game. Cloud only. ADDS TO EDGECAPS_V68_WALLS (08:28Z); REPLACES its laptop dump script and LAPTOP_WALLS_DUMP2.md.
Claude1 (08:31Z 6236778119, 08:33Z 6236803260): the V68 demo runs with the Rim ON (Rim v4, height sha 57fd7601, REACH_DESERTRIM_V67=on in every bat);
sweep the Rim first, base ground is optional; a lock on either ground counts as red.

## Walls on the Rim: no locks, no caps (measured, cloud rebuild)
The laptop dump was built on the BASE ground (desertrim_v67 off). The cloud re-posed it onto the Rim the way walline.gd places it with the Rim on
(`cloud_tests/tools/walls_rim.py`): every vertex on the Rim ground, every edge pitched onto its ground by RimParkV67.wall_tilt, and the Rim ground
itself as the game's 2 m height map tiles. On the Rim the set stands 6-7 m lower than on base, and the edges pitch -1.2 to 6.5 degrees.
- The re-pose matches the game's own rule run in Godot (`rimtilt_check.gd`: all 4 edges, height and basis to 4-5 decimals). Red: with the Rim off the
  same script gives the flat base pose (cloud/logs/rimtilt_off.log).
- Sweep: 2,867 spots, 2,670 standing, 3 marked; lock walk 0 confirmed; walk-ins 0. (cloud/logs/wsw_rim.log, wlw_rim.log, wapp_rim.log)
- Red for the sweep pipeline: the same sweep, lock walk and walk-ins find 18 locks and lock 18 of 18 walk-ins on the wrong-way ground plate (WALLS).
Guessed, not measured: the lowered and mid poses on the Rim. Measured in the cloud only, not on the laptop: the Rim pose itself (a rebuild, not a dump).
The laptop's v2b dumps settle both (LAPTOP_WALLS_DUMP2.md: Rim first).

## The height mismatch in WALLS is explained
The cloud's height file (57fd7601) is the Rim v4 bake, data/v67/desertrim/height_2m.r16. The base file is 4de3a577 (L0, 08:30Z). WALLS' "cloud gives
35.1-40.5 m under the wall" was the Rim ground; the laptop dump's 43.5-44.4 m was the base ground. Nothing changed on either machine.

## Which ground each EDGECAPS_V68 result used
| result | ground in the test | on the Rim (demo) |
|---|---|---|
| #95 rear bay (95 to 95d) | none: the site frame, the walk shell and ramps only | The game moves the site under the Rim and re-stamps its furrow (fps/v67/crashobj/crashobj.gd Rim branch, target from desertrim.json); its own check keeps the ground within 5 mm of the site frame. Not measured here; the PC rows with REACH_DESERTRIM_V67=on measure it in the game. The layout's origin y 51.95 is 29 m above the Rim pad at the old spot (22.75 m), so the move is what makes it work. |
| Anvil, ANVIL_b, ANVIL_c | flat box ground, every piece at the same height | Holds exactly: the Rim ground under the whole layout + 20 m is one flat pad at 45.645 m (25,160 nodes, spread 0.000 m; cloud/logs/rim_ground_check.log). Each piece stands on height_at at its origin, so the base shifts rigidly. |
| Walls (WALLS) | a plane through the base-ground origins | WALLS_b above: 0 locks on the Rim rebuild. |
| E2, Elephant (next) | model only, on a flat box ground | A craft parks on whatever ground: flat-ground results for the inside, the ramp toe meets the ground (checked on flat ground). |

Base ground (optional, low priority): the walls are measured on a plane through the base origins (WALLS). The Anvil on base is not checked
(the cloud has no base height file; ask L0 for data/v66/desert/height_2m.r16 in parts only if Claude1 wants base checked).
