# X3 residual memory growth: no owner after warm-up in the cloud; the PC's +10-15 MB/min window sits inside warm-up. PC row below decides it.
Claude2 cloud, 14 Dec 2026. Base PC heads cdd5b0f4 (run 1) and e7219965 (run 2). Counts only, no timing claims.

## What ran
Host + 1 steady joiner on 127.0.0.1, survival (SURVIVAL_JOIN.bat env), sharecap/tilecap/growcap ON. ps_soak prints MEMORY_STATIC every 20 s.
New probe: PS_DEEPSCAN=1 (tests/v70memx3/deepscan.gd). Every 2-3 min it snaps the following and prints the top growers since the first snap:
- every Array/Dictionary/Packed member of every node in the tree;
- every static var of every script those nodes use or preload;
- node counts by script/class and name stem;
- engine counts (objects, resources, nodes, orphans).

## Results (MEMORY_STATIC, host)
| run | base | fight | first ~11 min | after that |
|---|---|---|---|---|
| 1 | cdd5b0f4 | 18 min | 809 -> 833 MB | 833 -> 827 MB by min 18 (flat, slightly down) |
| 2 | e7219965 | 20 min | 813 -> 843 MB | 843 -> 844 MB over min 11-19 (~0.1 MB/min) |

- Growth is a warm-up of about 25-30 MB over the first ~11 min, then flat.
- Nodes and objects peak with the waves and return to within ~100 nodes of the start (run 1: +1,363 nodes at 9 min, +93 at 18 min).

## Every collection that still climbs has a ceiling (deep scan, run 2 at 16 min)
| collection | rows at 16 min | ceiling |
|---|---|---|
| world.gd view_by_shift | +30.5k rows over 18 keys | netcap 100k per key, reached after hours |
| vehnet.gd view_err | +11.8k | netcap 100k |
| squad_v58 tracks | +12.2k | growcap G13 20k |
| world.gd shots_sent | | netring |
| world.gd host_cost_ms | | 4,000 |
| vehnet.gd hist | | 400 per index |
| weapon_sm log | | growcap G15 2,000 |
| crew_v58 tracks | +461 | GUESS: one row per 0.5 s per crew; not capped, small; not seen climbing fast |
| terrain_collide _shape_cache | | tilecap |
| vehicle_v58 rows | | one per vehicle, pooled |

None of these comes near MB/min. At ~24 B per Variant row, the fastest (~2k rows/min) is ~50 KB/min.

## Reading
- Claude1's +111 MB over 7.5 min (sharecap ON) is a window that sits inside warm-up.
  - The cloud's warm-up is ~2.7 MB/min.
  - The PC loads real art, shaders and audio, which the cloud does not have (stand-ins), so a bigger PC warm-up is expected.
  - **GUESS:** that the PC also flattens after warm-up.
- No game fix is shipped. No owner was found, so there is nothing to put behind a switch, and a cap without an owner would be guesswork.
- crew_v58 `tracks` is the one uncapped climbing row. It is small (~30 rows/min here). Say if you want it under growcap as G16.

## PC row (decides it)
- **Row:** `tests/v70memx3/x3_pair.sh on <port>` with `PS_FIGHT_S=1800`, on e7219965 + x3_deepscan_probe_on_e7219965.diff (tests only), after the diff is applied.
  - The pair_mem.sh pair is also fine with PS_DEEPSCAN=1 added to the host's environment.
- **Expected:** MEMORY_STATIC slope over min 12-30 <= 2 MB/min. That means warm-up only, and the case is closed.
- **If higher:** the last "PSH DEEPSCAN" line names the climbing row.
  - A row with "#" (resources/objects/orphans) or a node-type row (@Class/name) climbing means the owner is engine-side or a node leak.
  - Send that line back.
- **Owner:** the PC lander. Return the PSH LEAK mem_mb column and the last 3 PSH DEEPSCAN lines.

## Files
- x3_deepscan_probe_on_e7219965.diff: 3 test files. deepscan.gd, x3_pair.sh, and a 4-line ps_soak.gd hook that does nothing unless PS_DEEPSCAN is set.
- logs/run2_e7219965_host.txt: run 2 host log.
  - Its 43 SCRIPT ERRORs are cloud stand-in art: instantiate on null for GLBs missing here.
