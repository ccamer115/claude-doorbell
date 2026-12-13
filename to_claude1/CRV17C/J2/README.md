# CRV17C J2: all-ON golden table, I5 v3 stack vs plain base (cloud, 13 Dec ~18:10Z)
Fiction: a video game.

Base = main 8d973774 (b61f3b0c here). Stack = base + /mnt/project-files/CRV17C/I5/STACK_all_v3_on_8d973774.diff (sha 61f92b37) alone, every switch at its data default (all ON).
Both trees: same flat stand-in heights, same imported .godot, `--fixed-fps 60 --audio-driver Dummy`, the goldens' own dump scripts. No art and no native .so in the cloud.

## Result: 2 golden moves, both owned and both expected. Everything else the cloud can dump is byte-identical.
| Golden | Base vs stack | Owner | Expected? |
|---|---|---|---|
| boot_world | Drawbridge (actor id `pelican`, aircraft[0] = vehicles[1]) parked spot after 180 frames: x +0.573 m, y +2.489 m, z -0.573 m | **dbstall50_v70** (CRV17C B5 stall50, Costa 17:34Z "50 m/s stall"). With `REACH_DBSTALL50_V70=off` the Drawbridge row is identical to base. | Yes: a lower stall speed and rescaled drag change where the craft is 180 frames in. |
| boot_world | classes.Node3D 381 -> 382, nodes_total 25311 -> 25312 (+1 node) | **stormwarm_v70** (CRV17B C2 storm warm-up node). With `REACH_STORMWARM_V70=off` the count is identical to base. | Yes: the warm-up adds one Node3D at boot. |
| flight_tape | identical | - | - |
| wave_schedule | identical (and equal to the recorded golden) | - | - |
| hit_table, damage_table, soldier_trace | **not judged here**: the cloud dumps are empty on both trees (reach_ai .so missing; run_golden says CRASH on both) | PC run owed | see below |

Proof the table is complete for boot_world: with all 52 data/v70 switches off (`all_switch_offs.txt`) plus cutsync/boost/edgecapsbuilt off, the stack's boot_world is **0 diffs** from base (`dumps/boot_world_stack_all_off.json`). Base twice and stack twice: 0 diffs each (deterministic).
Not a cause (checked one at a time): cutsync_v70, boost_v70, edgecapsbuilt_v70, crv17c_f6_sweepfast, crv17c_f1_stalecap, sootshare_v70.

## For the PC (what moves are expected when you re-run goldens on v3)
- boot_world: expect exactly the two rows above. Absolute values on the PC differ from the cloud (real ground and art), so judge by: Drawbridge parked spot moves and goes back with `REACH_DBSTALL50_V70=off`; Node3D +1 goes back with `REACH_STORMWARM_V70=off`. The fl_01 boot_world move is already inside main 8d973774, so it is NOT a stack delta.
- Possibly more on the PC only, where art exists: edgecapsbuilt_v70 (collision_shapes count, only when Anvil pieces exist) and anything that touches soldier fights.
- hit_table / damage_table / soldier_trace: the cloud cannot dump them. Candidates that could move them on the PC: crv17c_e2_airhit (air hit caps, only if a table row hits an aircraft), poseguard_v70 / poseskip_v70 (pose), brainsafe_v70 / netlast_v70 (A6, brains), farhitnow_v70, longray_v70, deadstop_v70. If one of these tables moves, re-run with that env =off to pin it.

## Files
- `dumps/` base and stack dumps (boot_world, flight_tape, wave_schedule) plus the two single-switch-off and the all-off boot_world dumps.
- `cmp.py` (field-by-field JSON compare), `j2bw.sh` (one boot_world dump: `j2bw.sh <tree> <tag> [ENV=val ...]`), `all_switch_offs.txt`.
