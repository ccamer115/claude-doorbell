# Z_HEARING (15 Dec ~10:30Z, cloud): feet-hearing grid measured: NO-GO, nothing to land
Fiction: a video game. Tree: v7d + REVIEW_STACK v7e (26a4ad53), cloud .so set (reach_sight 1.1). Fight: 200-soldier des_skirmish (Z_PERCEPTION/S4 rig),
5 s warm + 10 s, fixed 60 fps. Timer = wall us around the WHOLE feet block in brain_base._perceive (feet() + its loop), scratch probe, reverted.

## Why the O(n^2) picture is wrong here
Only ~14.6 brains think per tick (8,746 queries in 600 ticks), each over ~100 enemies: ~1,500 distance tests a tick, already in C++
(SightN.feet -> SightCast near_nodes, reach_sight 1.1+). A grid must be rebuilt every tick for each team (positions move): 2 x ~100 entries in GDScript.

## Measured (feet block ms per tick, cloud)
| arm | ms/tick |
|---|---|
| default (C++ near_nodes, hearnative + sightcast ON) | 0.53 |
| heargrid ON (per-tick grid, cells feet_m + 2 m, list order kept) | 0.61 / 0.69 (build alone 0.33-0.36) |
| sightcast OFF (GDScript stand-in list) | 0.78 |
| hearnative OFF (whole list, loop tests all) | 0.82 |
The grid beats the GDScript paths but is ~0.1 ms SLOWER than today's default. Building it costs about 7 linear scans; there are only ~15 scans a tick.
Same fight digest all arms (00be5c84...), shadow check 0 misses after a fix (below).

## Shot hearing (9 %)
Not built: the loop already starts at the first event newer than the brain's last think (<= 80 events, mostly 0-10 new), so a grid has even less to cut.

## Two things worth keeping
- **The fight digest does NOT catch hearing errors.** A first grid version had a bug (a typed cast copied a PackedInt32Array, so cells kept 1 entry):
  2,921 missed in-range enemies over 20 s, yet the per-tick position/hp/belief-count digest stayed identical. Any perceive_gather gauge needs a
  hearing-specific check (shadow: full test vs fast list, misses must be 0), not only the fight digest.
- GDScript trap: `(dict_value as PackedInt32Array).append(x)` appends to a copy.

## Better lever (for the Z_PERCEPTION owner)
The feet block's cost is the per-call Variant crossing (100 Node positions read through the API per query, ~35 us/query). Reading positions from a
native store (ReachSoldierStore, motionfuse 0.6) inside one perceive_gather call removes it: that is FINDINGS item 3, already owned there.

## Files
ref/ heargrid.gd, heargrid.json, hg_fight.gd (reference only, NOT for the stack: it would ship a slower path).
