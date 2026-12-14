# U5 scan table: longest functions and bare numbers in fps/v70 (REVIEW_STACK on fec5a422)
Tool: `python3 -I tools/v70/u5scan/u5scan.py report .` (before: logs/report_before.txt, after: logs/report_after.txt).
Length = non-blank, non-comment body lines. Bare number = a numeric literal in code that is not 0/1/2/-1/0.5/10/100/... and not in a const line, a data default (`"key", 70.0`), an index or a shader string.
Totals: functions 884 -> 890, 60+ lines 5 -> 2, 40+ lines 22 -> 20. Bare numbers 278 -> 220.

## Top 15 longest functions (before U5)
| # | lines | function | U5 action / reason left |
|---|---|---|---|
| 1 | 82 | fps/v70/joinhit/joinhit.gd check | SPLIT: check (16) -> _check_seat, _check_victim, _check_rate. Same checks, same order, same refusal strings. g_joinhit rows same A/B (A5 3-vs-4 is run-to-run noise, seen on the base too). |
| 2 | 72 | fps/v70/stormwarm/stormwarm.gd _spawn | SPLIT: _spawn (13) -> _spawn_label, _spawn_sprite, _spawn_mesh. ri_stormwarm verdict same A/B. |
| 3 | 66 | fps/v70/aigren/aigren.gd try_throw | SPLIT: try_throw (14) -> _release, _start_windup. Same rng call order. aigren gauge rows identical A/B, red identical. |
| 4 | 63 | fps/v70/chingun/chingun.gd ai_tick | LEFT: AI state step whose early returns share 10+ locals; a split needs a state object and an AIBUDGET rerun (rule 11, PC). |
| 5 | 62 | fps/v70/snapchunk/snapchunk.gd host_send | LEFT: builds one net packet byte by byte; a split risks the wire order and needs a LAN pair row. |
| 6 | 55 | fps/v70/rockvar/rockvar.gd prepare | LEFT: load-time builder, straight-line steps; low risk but the cloud rig has no real rock art to check it. Next candidate. |
| 7 | 53 | fps/v70/bastion/helm.gd drive | LEFT: Bastion gauges abort in the cloud rig (exit 134 on base and U5 alike), so no behaviour check is possible here. Constants named (below). |
| 8 | 53 | fps/v70/marinelan/marinelan.gd host_marines | LEFT: host net path; needs a LAN pair row. |
| 9 | 53 | fps/v70/rockcell/rockcell.gd end_for | LEFT: as rockvar (no rock art in cloud). |
| 10 | 51 | fps/v70/hawkfloat/hawkfloat.gd attach | LEFT: one-time attach, straight-line; Hawkmoth gauge needs craft art. |
| 11 | 49 | fps/v70/dbmissilefx/dbmissilefx.gd build | LEFT: mesh + material build (art numbers); splitting reads worse. |
| 12 | 47 | fps/v70/tankfp/tankfp.gd _fit_eye | LEFT: one search algorithm (nested sweep); splitting hides the loop. |
| 13 | 45 | fps/v70/stormwarm/stormwarm.gd _begin | LEFT: ordered warm-up steps; under the 60-line line after _spawn's split. |
| 14 | 44 | fps/v70/bastion/bastion.gd through_or_null | LEFT: nav query; Bastion gauges abort in cloud (as #7). |
| 15 | 44 | fps/v70/respawnsync/respawnsync.gd host_respawn | LEFT: host net path; needs a LAN pair row. |

## Top 30 files by bare numbers (before -> after)
| file | before | after | action / reason left |
|---|---|---|---|
| bastion/helm.gd | 19 | 10 | NAMED: CAM_FAR_M, PROMPT_PRIO, SENS_DEFAULT, AIM_PITCH_MIN/MAX, GUN_EL_MIN/MAX_DEG, SWEEP_TALL_M, CHASE_CENTRE_UP_M, CHASE_LOOK_AHEAD_M. Left: float guards (0.01, 0.05), seat/eye fallbacks that sit next to their data key. |
| dbmissilefx/dbmissilefx.gd | 17 | 17 | LEFT: mesh sizes and colours of one art build (single use each); shader text. Data rows would make art tunable but change the load path; art review item. |
| mon5/stormvol.gd | 16 | 6 | NAMED: CULL_MARGIN_M, CALM_FEATURE_K, CORE_DARK_*, ALPHA_GAIN_*, STRIKE_GAIN_*, WALL_FADE_IN_M, WALL_NEAR_M, WALL_FAR_M. Left: float guards, gust mix 0.35/0.65 (one formula). |
| stormwarm/stormwarm.gd | 16 | 3 | NAMED: WAIT_CAP_FRAMES, NO_CULL_MARGIN, LABEL_PIXEL_M, CARD_SIZE_M, SLOT_STEP_M, SLOT_LIFT_M, SLOT_DEPTH_M, LIGHT_RANGE_M, LIGHT_ENERGY. Left: two hidden-prop positions. |
| engoff/engoff_ring.gd | 15 | 15 | LEFT: HUD draw layout (px, font sizes, colours) in one _draw; belongs in the HUD theme as one batch, not piecemeal. |
| tackey/tackey.gd | 15 | 15 | LEFT: as engoff_ring (HUD panel layout). |
| killfeednet/killfeednet.gd | 14 | 0 | NAMED: JOINER_ID_BASE, HOST_PLAYER_ID, NAME_SEND, TEAM_SEND, NAME_READ, TEAM_READ, LINES_KEPT. |
| trebmissile/trebmissile.gd | 12 | 7 | NAMED: FAN_SLOTS, MIN_FLIGHT_S, UP_GUARD_DOT, BLAST_SEED_BASE. Left: parabola math (4.0 k(1-k), 16/3 arc length), muzzle offsets. |
| hawkfloat/hawkfloat.gd | 9 | 9 | LEFT: float guards; 0.26 (x2, gear gap) has no written meaning in code, so it is not named on a guess: author note owed. |
| padspawn/padspawn.gd | 7 | 7 | LEFT: fallbacks equal to the data rows they back; a ring of 4 corner offsets (+-0.5). |
| rockcell/rockcell.gd | 7 | 7 | LEFT: cell sizes 512/1024 are the mode names; shader defaults mirror the data row. |
| tankfp/tankfp.gd | 7 | 7 | LEFT: search step sizes inside _fit_eye (one algorithm). |
| basegunsnd/basegunsnd.gd | 6 | 6 | LEFT: dB clamp range for the data row, and Godot's own distance-attenuation formulas (same 0.00001 guard as the engine). |
| bastion/aa.gd | 6 | 6 | LEFT (time): real ones: flak id base -1150, rounds cap 160, blast falloff 0.6, muzzle 2.2 m (commented). Naming is safe; not done before the 20:15Z cut. |
| c2b/poolwarm.gd | 6 | 6 | LEFT: placement and light ranges of the shader warm-up props (one use each). |
| chingun/chingun.gd | 6 | 6 | LEFT: hint seconds, stand-in chest 1.2 m, a fixed rng seed 7070, up guard 0.95. Goes with the ai_tick split (AIBUDGET). |
| nospirit/exterior_standin.gd | 6 | 6 | LEFT: stand-in world bounds (test-only stand-in). |
| joinhit/joinhit.gd | 5 | 0 | NAMED: CHEST_UP_M (3 uses), END_SLACK_M, HIT_SLACK_M, DMG_SLACK, BURST_SNAP_M. |
| ringstrip/ringstrip.gd | 5 | 5 | LEFT: sha prefix length 8 in error text, 0.01 m match tolerance. |
| bastion/bastion.gd | 4 | 4 | LEFT: float guards and the through-gate mid point 4.46 m (fallback of a data row). |
| engoff/engoff.gd | 4 | 4 | LEFT: float guards and a sound fade. |
| friendpack/friendpack.gd | 4 | 4 | LEFT: 1 MiB read chunk (1 << 20) and sha prefix length 12 in messages. |
| lowfly/lowfly.gd | 4 | 4 | LEFT: 8-ray loops, a 64-cell block cap, a tilt bound commented at its line (0.15 >= sin 8 deg). |
| respawnsync/respawnsync.gd | 4 | 4 | LEFT (time): full HP 100 / 99.9 (player max). A named FULL_HP is the next easy one. |
| ridgeline/ridgeline.gd | 4 | 4 | LEFT: 0.01 m tolerances and a half-stagger (0.5). |
| aigren/aigren.gd | 3 | 0 | NAMED: HAND_FWD_M (2 uses), STALE_WINDUP_S. |
| driveseq/driveseq.gd | 3 | 3 | LEFT: dt clamps (0.001 s floor). |
| friendline/friendline.gd | 3 | 3 | LEFT: stand-in chest 1.2 m (commented), 0.75 m line radius, a guard. |
| g19fix/g19fix.gd | 3 | 3 | LEFT: clamp range 0.3..1.5 for a data row and a guard. |
| heatmap/heatmap.gd | 3 | 3 | LEFT: byte scale 255 and guards. |
