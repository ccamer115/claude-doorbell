# CRV17C Z1: posts_r7.gd:24 SCRIPT ERRORs on v3+main+N1b (diagnosis + one-line fix)

Claude2 cloud, 13 Dec 2026 ~20:00Z. Tree: 8d973774 + main 895bbfae + v3 (61f92b37) + N1b. The fix also applies clean on plain v3.

## Diagnosis
- **Line:** fps/v61/r7/posts_r7.gd:24, in `_on_r7_floor()`:
  `if hb != null and not ((hb as MeshInstance3D).global_transform * (hb as MeshInstance3D).mesh.get_aabb()).has_point(p):`
  Error: `SCRIPT ERROR: Cannot call method 'get_aabb' on a null value. at: _on_r7_floor (res://fps/v61/r7/posts_r7.gd:24)`, called from `place` (:39). Reproduced in the cloud with the same text.
- **Cause:** v3's CRV17B item 13 **crv13_hangarstrip** (fps/v70/crv/hangarstrip13.gd, default ON in data/v70/crv17.json, called from desert_game_node.gd:319 right after `_hide_ship`).
  - It sets `mesh = null` on every MeshInstance3D of the hidden Spirit hangar, and that includes the r7 ship's `Hull/outer_hull`.
  - The r7 ship is still registered as `R7.scene()`, so posts_r7's floor test reads outer_hull's mesh, which is now null.
  - v3 does not edit posts_r7.gd; it adds the strip that leaves the null behind.
- **Trigger:** every soldier spawn in the desert game that goes through `PostsR7V61.place()`:
  - fps/merge02/director.gd:281, the director's spawns;
  - fps/v64/fallfix/deck_snap.gd:31/33;
  - only at a spot with y between -2 and 125 m, which covers almost all desert ground.
  - The PC's 12 errors are about 12 spawns.
- **Why only the PC's run shows it:**
  - Under -s/--script (gauges, goldens, the cloud K2 smoke) the strip does nothing unless REACH_CRV13_HANGARSTRIP=on.
  - PLAY_SAFE*.bat sets REACH_CRV13_HANGARSTRIP=off.
  - So only a real PLAY.bat run (the strip ON from data) hits it.
- **Effect on the player:** none in play. After the error, `_on_r7_floor` returns false. `place()` then returns the asked spot, because `demo_desert.active` is true, so every soldier still spawns where it was asked to (the gauge checks this: `place_same=true`). The cost is one SCRIPT ERROR line plus a stack trace in the log per spawn, and a small print cost at spawn time.
- **Base:** not present in 8d973774, main 895bbfae or main be98dcaf. None of them has hangarstrip13; the be98 diff touches only n18, storm_view and wfxwarm. So outer_hull's mesh is never null there. The error exists only with v3, and v3+main+N1b inherits it.

## Fix (one line, no switch)
posts_r7.gd:24 now reads: a hull whose mesh has been released is "not r7's floor":
`if hb != null and ((hb as MeshInstance3D).mesh == null or not (...).has_point(p)):`
- With the strip ON, the result is the same as today (false, and the spot is unchanged), just without the error.
- With the strip OFF, or anywhere outside the desert, nothing changes: the mesh is present and the old test runs as before.
- No switch is needed: the fixed line does exactly what the old line did whenever the hull mesh exists.

## Gauge + red
tests/v70z1/z1_posthull_gauge.gd + run_z1.sh:
- builds a stand-in r7 ship (Hull/outer_hull with a box mesh) and registers it with R7;
- lowers it 6 km as _hide_ship does, sets the desert active, and runs the REAL hangarstrip13.strip() with the env forced on;
- calls `_on_r7_floor` and `place()` on a desert spot.
- PASS = stripped, floor false, spot unchanged, and 0 SCRIPT ERROR lines from posts_r7.gd.

| Run | Result |
|---|---|
| Fixed | `Z1 RESULT PASS (posts_r7 errors=0)` |
| Red: unpatched posts_r7.gd | `Z1 RESULT FAIL (posts_r7 errors=2)`, the same error text as the PC |

## PC check
Apply z1_posthull_fix_on_v3_main_N1b.diff and re-run the stack smoke with PLAY.bat (strip ON). Expect 0 `posts_r7.gd` SCRIPT ERRORs, with the same spawn count and spots.

## Files
z1_posthull_fix_on_v3_main_N1b.diff (3 files: posts_r7.gd one line, the gauge, the runner), cloud_logs/gauge_fixed.txt, cloud_logs/red_unpatched.txt, SHA256.txt.

## SWEEP (13 Dec ~20:05Z): every other reader of a hangar mesh that hangarstrip13 can null
**What gets stripped.** strip() walks game.world (ship_builder: hangar boxes, doors, the r7 ship with Hull/outer_hull and Hull/room_*, Astra hangar props), game.exterior, and game children whose script is presentation.gd.
- A cloud dump of the stripped nodes (temporary print, not delivered) found 166 meshes: 132 under door.gd and 34 ship_builder boxes. The cloud has no r7/exterior art, so the PC strips more.
- Soldiers, vehicles, effects batches (fps/systems/effects.gd, under game), rifle targets (under game) and every desert node are NOT under these roots.

**Static sweep.** grep for `.mesh.<call>` / `.multimesh.<call>` found 96 sites in 48 files (fps, sim, client). Each site is classed by whether it can see a stripped node:

| Group | Sites | Guarded? | Runs in the desert? |
|---|---|---|---|
| fps/v61/r7/posts_r7.gd:24 `_on_r7_floor` | 1 | **was not**; FIXED above | yes: spawns (director.gd:281, fallfix deck_snap) |
| fps/v61/r7/exterior_r7.gd:43 `hull_box` | 1 | yes (`mi != null and mi.mesh != null`) | can be called; safe |
| fps/world/exterior.gd:69 `add_hull_collision` | 1 | yes (`mesh != null`) | no: setup only, before the strip |
| fps/v58/astra_props_v58.gd:115 | 1 | yes; reads its own template scenes, not hangar nodes | no (build time) |
| fps/systems/combat.gd:202 `rendered_line_clear` | 1 | yes (`mesh != null`) | hangar remote gunnery only |
| fps/v58/kerel_v58.gd:408 | 1 | n/a | no: Kerel board only |
| fps/builder/builder.gd:703 `match_bar.mesh.size` | 1 | no guard, but own BoxMesh; the map-builder tool is never under the game roots | no |
| Tree walkers that could meet any node: tacmapreal:257/267, shots/hitshape:39/77, drawmerge/livemerge:102, desert/drawmerge:138-149, preload:96-97, wfxwarm/warm:173-176, crash/mgr:689-815, vehsweep/d77_paint:17-20, banshee/loader:128, client predrop_v58:703-711 | 22 | yes, all check `mesh == null` / `multimesh == null` first | yes; safe |
| Own-model readers (the mesh they just loaded or built: rocks, survival ship, storm rig, walker rig, motion, beetlefit, veh2_props, vehicle_v58, vehdmg, merge02 soldier, anvil_layout, highborn7, walline, pelsite, hulldmg, sights, mothp3, treadroll, skinsoldier, skinfold, lance model, vehcard, craft_anim, arms_geom, wreckrest, ffx02 hull, vehparts, vehlot, ads, client space_fx / feel_recorder / model_table) | ~65 | not needed: never hangar nodes | some; safe |
| MultiMesh: fps/systems/effects.gd:498-512, 695 (`batches[id].multimesh.*` every frame) | 4 | no guard, but the batches live under game (demo.gd:131), not under a stripped root | yes; safe |

Also checked: the r7 doors (fps/v61/lightdoor/door.gd `_physics_process`) and roomhide.gd only WRITE meshes or visibility, so nulled meshes do no harm there.

**Dynamic check.** On the fixed v3+main+N1b tree, the K2 smoke (desert 60 s + survival 300 s game time) was run with REACH_CRV13_HANGARSTRIP=on and compared with off (PLAY_SAFE_N1b):
- desert PASS, 0 new bad line kinds;
- survival PASS, 0 new bad line kinds;
- log: cloud_logs/sweep_smoke_strip_on_vs_off.txt.
- Limit: the cloud hangar has only doors and boxes (no r7/exterior art), so the PC PLAY.bat smoke is the real proof for the r7/exterior meshes.

**Verdict:** posts_r7.gd:24 was the only unguarded reader that runs in the desert. No further fix is needed.
