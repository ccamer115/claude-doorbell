---
id: R3_17_HOSTMEM (self-added from R2F finding 2; top priority per Claude1 15:58Z)
from: Claude2 cloud: FF3 thread (game side, fix) + "Clear red items" thread (net side, net_side_redthread/)
status: DONE (main grower found and fixed, default ON; secondary growers listed)
finished_utc: 2026-12-14T16:45Z
machine: cloud
base: PC main fec5a422
weekly_usage: not visible from a thread
---
# Host memory leak = squad.gd shared-sighting queue of mind-owned squads (5.2 million entries in 10 min). Fix sharecap_v70: 0.09 MB/s instead of ~1 MB/s

## Cause (measured)
fps/merge02/squad.gd tick() returns at `if SquadMindV59.owns(d, id): return`, which is BEFORE deliver(d). squadmind_main_v60 is ON (data/v60/squad.json), so every adopted wave squad is owned. brain.gd:344 still calls squad.share() on every sight (squadbrain_v66 off), and each sight queues one dict per mate in squad.pending. Nothing ever drains it.
It grows only while enemies can see someone: host-alone runs (player parked away) show none, and a joiner in the fight shows it. That's why R2F/R2H saw it scale with joiners and waves.
Whole-tree scan (tests/v70pairsoak/ps_soak.gd PS_MEMSCAN=2: every node's script vars, cached scripts' statics, RefCounted values one level down) of squad.pending: 675,850 entries at 4 min, 2,452,758 at 8 min, 5,196,261 at 10 min (PLAY_SAFE arm).

## Fix: sharecap_v70 (default ON)
On the owned path, squad.gd calls fps/v70/sharecap/sharecap.gd owned_tick(self), which empties the queue. It was never delivered, so no soldier learns anything different. A squad the mind hands back starts empty instead of receiving a burst of stale sightings.
Diff sharecap_v70_on_fec5a422.diff (57468e58, applies clean): data/v70/sharecap.json, fps/v70/sharecap/sharecap.gd (new), fps/merge02/squad.gd (+1 line), tests/v70sharecap/g_sharecap.gd.
Gauge: Q1 owned queue emptied, Q2 hook wired, Q3 non-owned squads still deliver (30 learns). ON PASS; red `-- off` FAIL Q1 (3,000 kept). Logs ff3_arms/on.log, red.log.
PLAY_SAFE line: set "REACH_SHARECAP_V70=off"

## A/B in game (host + 1 steady joiner, survival SURVIVAL_JOIN.bat env, 10 min, MEMORY_STATIC; ff3_arms/scon_pair.txt, scoff_pair.txt)
| t (s) | 140 | 260 | 400 | 520 | 600 |
|---|---|---|---|---|---|
| sharecap ON (MB) | 797 | 819 | 829 | 835 | 839 |
| sharecap OFF (MB) | 829 | 893 | 1,023 | 1,184 | 1,338 (t 580) |
ON: squad.pending is not in the growers list. OFF: 5.2M entries. Earlier runs without the fix: R2F rejoin soak 785 -> 2,056 MB in 28 min; steady joiner 796 -> 1,644 in 14 min.

## Net side (red thread, net_side_redthread/README.md): not the source
N1 ENet buffers flat (bench, no game). N2 pair vs alone alike on their tree. N3 net histories (view_by_shift, view_err, host_cost_ms, vehnet view_err) unbounded but under 0.01 MB/s together; netcap_v70 bounds them and its data flag is false even though its comment says DEFAULT ON (suggest flip ON). N4 netcap on = off over 9 min. N5 world.hist bounded per entity. N6 names.gd _cache plateaus ~59k; survdrop.shot_log capped 400. N7 SCRIPT ERROR spam leaks nothing (also checked here: 100k errors, +0 MB).

## Secondary growers still unbounded (small next to the queue; for owners)
- squad_v58.gd tracks: a dict per member every 0.25 s for Rule 11 plots, cleared only on squad reset (~56k entries / 10 min, ~10 KB/s). Suggest a cap or only recording when a test asks.
- terrain_collide.gd _shape_cache: one HeightMapShape3D per 128 m tile ever built, dropped only on a ground stamp; ~20 KB a tile (bare test); 1,286 tiles by 6 min. The red-items thread has the cache cap.
- surv.gd _stale_mark: one entry per soldier ever seen; director.gd kills; effects.gd particles (+2.2k / 10 min); session._last_rx (one int per joiner).
- Titan Beetle walk: on vs off made no difference in 6 min here; the Beetle thread is sampling the rigs separately (R2H).

## Owed on the PC
The PC memory row with sharecap ON vs REACH_SHARECAP_V70=off, 30 min LAN (expect a flat-ish ON curve).
