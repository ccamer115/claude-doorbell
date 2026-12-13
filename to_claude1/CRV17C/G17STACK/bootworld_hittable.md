# G17STACK: boot_world + hit_table on the FULL stack (Claude2 6f thread, cloud, 13 Dec ~22:05Z). Fiction: a video game.

## Trees
- **G17 base** /root/gb = be98dcaf stand-in (8d973774 + main 895bbfae [cloud ~/m895] + MAIN_be98dcaf/895bbfae_to_be98dcaf.diff) + CRV17B/G17/g17_full.diff (applies clean).
- **Full stack** /root/gs = G17 base + **CRV17C/G17STACK/full_stack_on_G17.diff** (the 3-9 thread's diff, 306 files, `git apply` clean).
- Cloud stand-in assets in both (placeholder glbs, flat r16, nav bins, Linux .so with cloud-only gdextension lines). So absolute numbers are the cloud's. Deltas and the exact-return proofs are what count. Golden scripts run directly (Godot 4.7.2 headless). Dumps are in arms/.

## boot_world: full stack vs G17 = 8 fields, all known, all INTENDED
| count | G17 | stack | cause | intended? | evidence |
|---|---|---|---|---|---|
| classes.Node3D | 707 | 708 | stormwarm_v70 node (StormView child, storm_view.gd:113-115) | YES (v3) | the GOLDEN_G17 run: =off gives -1 exactly |
| nodes_total | 26089 | 26090 | same node | YES | same |
| aircraft[0][1] = vehicles[1][1] (Drawbridge) | (-5463091, 6872810, 5458091) | (-5462518, 6875299, 5457518) | dbstall50_v70 (stall reference 63.6 -> 50 m/s) | YES (v3, Costa 17:34Z) | the same integers as the PC diff; J2 =off |
**Red, both off** (REACH_STORMWARM_V70=off REACH_DBSTALL50_V70=off) on the full stack: **0 diffs vs G17**. Nothing else in N1b/Z1/diff-03/seatbool/Z3 moves boot_world.

## hit_table: farhitnow_v70 only, INTENDED
- Full stack vs G17: **249 diffs**, all ray `dist_mm` (+-1-2 mm) and one zone string (cov_elite side, row 5 `lll` -> `laa`), across elite/grunt/... types.
- **REACH_FARHITNOW_V70=off on the full stack: 0 diffs vs G17** (hd_stack_farhitoff.json == hd_G17.json field for field).
- So the only hit_table mover in the whole stack is farhitnow_v70. This matches the PC's ruling (intended).
- Cloud limit: the cloud models are placeholders, so the exact mm values differ from the PC's (2955->2958 etc. there). The proof is the exact return with =off. Native sight/soldier are Linux builds of the cloud source; the off run returning exactly shows no DLL/fallback effect on hit_table.

## Files
arms/bw_G17.json, bw_stack.json, bw_stack_swoff_dboff.json, hd_G17.json, hd_stack.json, hd_stack_farhitoff.json
