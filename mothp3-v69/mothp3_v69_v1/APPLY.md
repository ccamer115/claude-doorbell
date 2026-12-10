# MOTHP3 V69 v1: the approved Moth as the game model (10 Dec 2026)

Costa approved the round 4 Moth and its finish ("family satin, blue glow") and said "Approved please continue" (10 Dec 14:53Z).
This package binds it to the flyable id `banshee` (shown as Moth) behind switch `mothp3_v69`, OFF by default.
The id `amalgam_moth` does not exist in the game: the Moth is the id `banshee` with a display rename.

## What is in it
- `files/assets/v69/mothp3/Moth_P3_game_LOD0.glb`: 50,820 triangles (46,800 skin + 4,020 barrels, rings, visor lens, nozzle and muzzle glows), one mesh, one material, one draw. Baked 2048 maps: colour, normal, occlusion/roughness/metal, glow. 18 sockets. Bow +Z, up +Y, metres, design origin (lowest point 1.661 m under it).
- `files/assets/v69/mothp3/moth_p3_fps.tscn`: wrapper (turns the bow to -Z, lifts 1.6609 m so the pod tips sit at the craft origin). Its script `fps/v69/mothp3/finish.gd` sets the light clear coat the glTF import drops.
- `files/assets/v69/mothp3/moth_p3-collision.json`: 17 convex pieces (36 points each) in 6 zones: HULL x7, WEAPONS x3 (chin cannon, 2 gun pods), ENGINE_L, ENGINE_R, WING_L x3, WING_R x3. Fit: the hitbox stands off the skin by 3.5 cm at p90 and 19.8 cm at one spot (rule limit 15.7 cm); the two dorsal fins and the gun barrels are visual only.
- `files/data/v69/mothp3.json`: the switch, the overlay rows (model, hitbox, size 7.851 x 3.084 x 6.926 m, seat, boarding and exit points, chase camera 11.5 / 3.6 / 6.5, engine sockets), gun sockets, mass boxes, expected numbers, guesses.
- `files/fps/v69/mothp3/mothp3.gd`: the one reader. `files/tests/v69mothp3/mothp3_probe.gd`: the fit probe.
- `extras/Moth_P3_game_LOD1.glb` (15,910 triangles, 1024 maps) and `LOD2.glb` (4,119, 512 maps). NOT bound: the game uses Godot's import-time auto LOD and one visibility range per craft (fps/v65/lod/meshlod.gd). They are here for the commander view, wrecks or a later hand LOD.

## Apply
    python3 -I tools/patch_mothp3_v69.py <tree> --check
    python3 -I tools/patch_mothp3_v69.py <tree>
    godot --headless --path <tree> --import          (new GLB: one import pass)
`--revert` takes it out. 4 hooks, each marked `# V69 MOTHP3`:
1. `fps/v59/banshee/loader.gd` `_read()`: lays the overlay rows over data/v59/banshee.json.
2. `fps/v61/look2/loader.gd` `sit_drop_for()`: the bound model's collision file.
3. `fps/v65/vfx2/glue.gd` `craft_sockets()`: main guns fire from MUZZLE_TIP_* (alternating pairs), the stand-in from MUZZLE_CHIN.
4. `fps/v67/flightdmg/flightdmg.gd` `mass_props()`: hull mass stays on the old model's three pieces.

Switch: `REACH_MOTHP3_V69=on|off` (wins) or flags.mothp3_v69 in the json. Red controls: `REACH_MOTHP3_CONTROL=oldbox` (old hitbox under the new model), `oldeng`, `newmass`.
Turn ON only together with `hovertrim_v68` (MOTH_V68e), like every Moth switch.

## Two things the flight physics reads from the model (found by mo01, 10 Dec)
- Support points. Points under the wing-tip pods parked the craft 1 degree nose down; hover then drifted 1.8 m/s hands off and Z at rest pulled 1.59 g (mo01 z0 FAIL, both rates; logs in results/found_failing/). The package keeps the old model's four support points, so parking and takeoff are the old ones. On uneven ground the pod tips can sink or float: PC visual row.
- Mass. flightdmg weighs the hull from hitbox pieces over 3 m3. 15 of the 17 new pieces are under that, so hook 4 keeps the old three boxes. mo01 does not see this (it passes either way): no gate proves hook 4 yet.
- Still different with the switch on, by design: the two 900 kg engines sit at the real drives (0.64 m off the centre line, 3.0 m aft) instead of 2.83 m out. Centre of mass (0, 0.94, 0.40) -> (0, 1.13, 0.58); roll inertia 33,637 -> 19,027 kg m2 (pitch 45,800 -> 52,816, yaw 68,515 -> 62,783). Engine hit boxes follow the drives. mo01's eight bars read the same on and off; roll feel is Costa's to judge. `oldeng` puts the old engine spots back for an A/B.

## Results (cloud Linux, Godot 4.7.2 headless, combined Moth tree = V68 fold2 + PC_BATCH 08/08c + MOTH_V68d + MOTH_V68e)
results/cloud_2026-12-10/: mo01 ON PASS (8 bars), mo01 OFF PASS (same numbers: hands off 3 s lost 0.01 m, z0 1.01 g), probe ON PASS (13 checks), probe OFF PASS (old row exactly), probe red oldbox FAIL (BIND, HITBOX, SEAT).
Baseline before the package: mo01 PASS, same numbers. Patch check, apply and import clean on both trees.

## Owed on the PC (timing and pictures stay there)
1. `godot --import`, then probe on / off / red.
2. mo01 on and off (rows.json), plus mo00, mo08, mo12 from MOTH_V68d with the switch on.
3. Draw calls and frame time with the Moth on screen (old model: 1 draw, 31,660 triangles; new: 1 draw, 50,820) and a perf hold.
4. In-game stills and a turntable for the review page; check the pod tips on sloped ground, the boarding point, the chase camera, gun bolts leaving the barrels, engine glow on the nozzles.
5. AIBUDGET is not touched (no AI code), no rerun needed beyond the standing one.
6. Not done here: `data/v68/engsock_models.json` pin for the Banshee row (test-only file, status PENDING-MODEL), a put-back row for `mothp3_v69` in fps/v68/putback, tactical map icon, wreck/breakup pieces.

## Guesses for Costa
Pilot lies inside the hull under the hump, in by a top rear hatch (ENTRY_PILOT). Boarding point beside the left drive boom. Chase camera pulled back for the wider span. Parked level on the pod tips with no legs.
The design is original and unchanged from the approved look model: nothing was moved toward any existing craft.
