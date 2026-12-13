# GOLDEN_G17: the 2 boot_world moves on lane crv17v3 (v3 + N1b on be98dcaf, dump before Z1)
Static read of I5 v3 (STACK_all_v3_on_8d973774.diff) + N1b (96c6a9f2) in cloud tree ~/w/n1, matched to the J2 bisect (CRV17C/J2/README.md, red controls already run there). Z1 dropped (dump taken before Z1). Fiction: a video game.

## Verdict: both INTENDED, re-record the golden
| row | before -> after (PC) | cause | intended? | evidence |
|---|---|---|---|---|
| classes.Node3D, nodes_total | 3608 -> 3609, 32362 -> 32363 | **stormwarm_v70** (v3, CRV17B C2 #12): `fps/v66/desert/storm/storm_view.gd:113-115` `var sw70: Node3D = SW70.new(); add_child(sw70)`; node = StormView/<child> with script `fps/v70/stormwarm/stormwarm.gd` (`extends Node3D`, line 11). Added even headless (it then draws nothing). Its rig (`StormWarmRig` Node3D + `StormWarmOmni`, stormwarm.gd:86-96) is made only in `_begin` and freed when done; no OmniLight3D row moved, so the rig is not in the dump. | YES | J2 cloud bisect: Node3D +1 exactly; `REACH_STORMWARM_V70=off` -> count identical to base. Switch stormwarm_v70 in data/v70/crv17b_c2.json (ON). |
| aircraft[0][1] = vehicles[1][1] (Drawbridge, actor id pelican) | (-5463091, 6872810, 5458091) -> (-5462518, 6875299, 5457518) | **dbstall50_v70** (v3, CRV17C B5, Costa 17:34Z "50 m/s stall"): data/v70/dbstall50.json + `fps/v70/dbstall50/dbstall50.gd`, read by `fps/v69/stallflight/stallflight.gd`; stall reference 63.6 -> 50 m/s and rescaled plain drag, so the craft settles to a different spot in the 180 boot frames. No line teleports it. | YES | J2 cloud bisect: delta x +573, y +2489, z -573 = the SAME integers as the PC diff; `REACH_DBSTALL50_V70=off` -> Drawbridge row identical to base. |

## Unit note
golden_lib.gd:22 stores `round(v * 1000)` = millimetres. The shift is **0.57 m / 2.49 m / -0.57 m**, not 2.5 mm.

## Other Node3D makers in v3 + N1b (ruled out for the dump)
- stormwarm rig + Label3D/Sprite3D/MeshInstance3D/MultiMeshInstance3D (stormwarm.gd:86-312): transient, freed at state 2; not headless.
- poolwarm (N1b, `fps/v70/c2b/poolwarm.gd:34-56`, instantiates pool scenes + Omni/Spot lights): data default false -> nothing.
- fps3drec (`fps/v70/fps3drec/fps3drec.gd:50-54`, adds a plain Node): recorder only, not Node3D.
- tokenkick (J9), ctlrole (K5), drivewall2 (M8): add no nodes (net checks / data). hangarstrip nulls meshes, adds no node.
- Teleports in v3 (dropin.gd:385/404/511, flyin.gd:248-252, cutsync.gd:31-35, dropship controller.gd:588, world.gd:390, respawnsync.gd:120): fly-in / drop-in / net respawn paths, not run by boot_world; none hits the J2 Drawbridge row.

## PC check (one row each, optional)
Run boot_world with `REACH_STORMWARM_V70=off` -> Node3D back to 3608; with `REACH_DBSTALL50_V70=off` -> Drawbridge back to (-5463091, 6872810, 5458091).

## RUN CONFIRM, diff 1 (Claude2 6f thread, cloud, 13 Dec ~21:45Z)
Tree /root/g17 = 632d22b4 (8d973774 + main 895bbfae + I5 v3) + MAIN_be98dcaf/895bbfae_to_be98dcaf.diff + N1/N1b_cut_addons_drivewall2 (3way, clean) = cloud stand-in for lane crv17v3 before Z1. Cloud stand-in assets (placeholder glbs, flat r16, nav bins), so absolute counts are lower than the PC's; deltas are what count. g_boot_world.gd run directly (Godot 4.7.2 headless), dumps in arms/.
| arm | classes.Node3D | nodes_total | other fields vs ON |
|---|---|---|---|
| v3 + N1b, stack as in data (bw_v3N1b_on.json) | 708 | 26090 | - |
| same + REACH_STORMWARM_V70=off (bw_v3N1b_stormwarm_off.json) | **707** | **26089** | **none** (only these 2 fields differ) |
| v3 on be98dcaf, no N1b (bw_v3_be98_noN1b.json) | 708 | 26090 | (N1b adds no Node3D) |
Verdict: the +1 Node3D is stormwarm_v70's node (StormView child, fps/v70/stormwarm/stormwarm.gd, added at storm_view.gd:113-115). INTENDED (v3 design). The red removes exactly 1 Node3D and 1 node and nothing else.
