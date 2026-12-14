# T4 per-frame cost scan: measured table + the rest (Claude2 cloud, 14 Dec 2026). Fiction: a video game.

Tree: PC main fec5a422 + REVIEW_STACK_on_fec5a422.diff (sha 50280536). Rig: cloud stand-in art (box/soldier glbs, 4x4 pngs), Godot 4.7.2 headless.
Run: desert survival single player (SURVIVAL_JOIN.bat env, no net), 60 game s, ~145 process fps on the cloud CPU. **The cloud desert has 0 soldiers**
(no nav_soldier.bin): firebase, vehicles, HUD run; brain/AI, waves, net, hit paths do not.

## Method
1. Static: tools/scan.py follows same-file calls from every _process/_physics_process and lists get_node / $ / find_child(ren) / groups / load /
   .new() / FileAccess / JSON / getenv / string building: 1,556 hits in 156 files (strfmt 726, new 300, load 274, env 71, file 56, find_child 51,
   get_children 36, get_node 35, groups 7). A static graph over-counts (one-shot and guarded branches), so the runtime count decides.
2. Runtime: tools/instr_t4b.py (scratch copy only) wraps every OS.get_environment / FileAccess.open / get_file_as_string / JSON.parse_string /
   bare load() in fps/ and sim/ with a per-source-line counter (tools/cct4.gd); tests/v70tickcost/run.gd (R2L) counts 60 s of play.
3. Per-call cost: tools/bench_t4.gd, 3 rounds, 20,000 calls (2,000 for file parses).

## Per-call cost (cloud CPU, us/call, 3 rounds)
| call | old | framecache_v70 |
|---|---|---|
| load("res://...") of a loaded script | 1.27-1.79 | 0.49-0.51 |
| deathcam.json open + parse | 10.9-11.1 | 0.42 |
| firstshot.json open + parse | 39.7-40.0 | 0.41 |
| OS.get_environment + to_lower | 0.23-0.28 | kept string through a static call 0.52-0.63 (SLOWER: not shipped) |

v2 note: the shipped mechanism is perfload_v70 (fps/v70/perfload ld() + new json()); the column header "framecache_v70" above = the same kept-reference path.

## Measured per source line, 60 s, before -> after (logs/count_before.txt, logs/count_after.txt)
| line | kind | calls/s before | after | fixed? |
|---|---|---|---|---|
| fps/v67/hudimp/hudimp.gd:165 nm() | load names.gd | 870 | 0 | yes |
| fps/v67/hudimp/hudimp.gd 84/170/198/225/230/317/354/357 | load | 145 each | 0 | yes |
| fps/world/exterior.gd:94 is_space() | load | 145 | 0 | yes |
| fps/v64/spot/hud.gd:88, :111 | load | 145 each | 0 | yes |
| fps/v64/feel/feel_hud.gd:336 _draw | load | 145 | 0 | yes |
| fps/ui/hud_theme_v58.gd:83 _draw | load | 145 | 0 | yes |
| fps/ui/aim_v58.gd:43, :88 | load | 145 each | 0 | yes |
| fps/v65/hud2/draw.gd:337 spot() | load | 145 | 0 | yes |
| fps/v66/desert/terrain_collide.gd:69 | load | 60 | 0 | yes |
| fps/v66/desert/drawmerge.gd:246 fix_on() | load | 60 | 0 | yes |
| fps/v66/desert/desert_game_node.gd:790 _waves | load | 60 | 0 | yes |
| fps/v64/radar/radar.gd:150 (2 calls), :218 | load | 19 + 10 | 0 | yes |
| fps/v66/bfflight/land.gd:22 applies() | getenv REACH_BFLAND_V70 | 2,400 | 2,400 | no: getenv 0.26 us, a cache is slower |
| fps/v59/hudtext/loader.gd:42 value() | getenv | 1,305 | same | no (same reason) |
| fps/v65/hud2/loader.gd:62 choice() | getenv | 290 | same | no |
| hexgrid control(), feel_director:215, desert_game_node:788, tacmap3d:816 | getenv | 145/145/60/6 | same | no |
| tacmap3d.gd:837, rockall.gd:32 | load | 2 / 0.5 | same | no (rare) |
| **total counted calls** | | **7,751/s** | **4,353/s (all getenv)** | |

Saved on this rig: 3,398 load()/s x ~0.8-1.3 us = **~2.7-4.4 ms per game second, ~0.02-0.03 ms per frame** at 145 fps. Small: the per-frame load()
and getenv cost was already low after perfload_v70. Getenv total is ~1.1 ms per game second (4,350 x 0.26 us).
Not seen in the cloud count (no death, load screen before the count starts), found by reading, fixed and gauged:
- fps/v66/c1/deathcam.gd cfg(): open + JSON parse **every frame of the 7 s death camera** (~11 us a frame) -> parsed once.
- fps/v67/firstshot/firstshot.gd _doc()/value(): open + JSON parse on every value() call, **several a frame on the load screen** (~40 us each) -> parsed once.

## The rest: found, not fixed here, PC GDPROF row needed (soldier/net paths do not run in the cloud desert)
| # | where | what | why not fixed now | PC row |
|---|---|---|---|---|
| 1 | fps/v66/desert/desert_game_node.gd ~705 (desmerge_v66 bake loop) | every physics tick walks every soldier and calls has_meta("desflat_done_v66") until it finds 2 un-baked; once all are baked it walks the whole list every tick | a cursor changes which 2 soldiers bake first if the list reorders: not behaviour-identical without a test | GDPROF DESMERGE-WALK: 100/200 soldiers, ms in DesertGame._physics_process; fix = a not-baked count that skips the walk at 0 |
| 2 | fps/v66/elephantaa/seat.gd:252-273 | per physics tick per AA seat: get_nodes_in_group("aa_target") + new cands Array from every vehicle | cost scales with AA seats x vehicles; 0 AA seats in the cloud run | GDPROF AA-SEAT: Elephant AA seated + 20 craft, us per tick |
| 3 | fps/merge02/soldier.gd:509-517 _process | riding / dying soldiers: director.get_node_or_null("CrowdV66") twice a frame each | get_node_or_null by name ~0.2 us; only riders and the dying | GDPROF SOLDIER-PROC with 20 riders (expect < 0.05 ms) |
| 4 | fps/v66/pelmode/pelmode.gd:92 gear_ex() | find_children("*", "CollisionObject3D") on the whole craft every 30 physics frames per landing craft | kept 30 frames already; cost per craft unknown with real art (stand-in glbs have ~1 node) | GDPROF PELMODE-GEAR: 6 craft landing, us per gear_ex refresh |
| 5 | fps/v67/net/world.gd:546-607, :1174 | OS.get_environment("NET_PRED_DUMP") up to 4x per host tick per remote + client tick | getenv 0.26 us: ~0.1 ms/s at 4 players; not worth a switch | none (listed for the reviewer) |
| 6 | fps/v67/survival/surv.gd:393 | getenv REACH_SURVIVAL_TRACE every physics tick | 60 x 0.26 us = 16 us/s | none |
| 7 | fps/v66/desert/vehlot.gd:152 | get_node("Lot") per parked lot per lot tick (4 Hz) | cheap, 4 Hz | none |
| 8 | fps/v66/preload/warmsweep.gd _value() | open + JSON parse per call, called from the warm-up _process (load screen only) | callers read arrays it returns (late types/dists) and some may mutate: needs a per-caller audit | GDPROF LOADSCREEN: warm-up ms per frame before/after |
| 9 | fps/v66/wfxwarm/warm.gd:425 _process | find_children("*", "AudioStreamPlayer") every frame while the warm-up runs | load screen only | same LOADSCREEN row |
| 10 | HUD draw (hudimp_draw, feel_hud, spot hud) | string building ("%" formats, str()+) every frame: 726 static hits | allocations, not measurable in the cloud without soldiers/kill feed | GDPROF HUD-DRAW: 100 soldiers + kill feed, ms in CanvasItem draw |
