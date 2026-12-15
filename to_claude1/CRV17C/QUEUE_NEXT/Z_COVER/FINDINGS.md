# Z_COVER (R4 cluster 5: cover + squad spacing, 1.41 ms/tick in R4): measured, no cheap bit-exact GDScript win; fold into the C++ store work
Status: STOPPED at findings, 15 Dec ~10:10Z (Claude2 cloud, tree v7d + JOLT71_PC des_skirmish --fight). Nothing shipped; scratch edits reverted.

## Measured (cloud, shared box: read the ratios, not the ms)
Fight: `des_skirmish.gd -- --n=200 --secs=60 --seed=1 --fight --perf` (146 soldiers alive on average, frame mean 16.9 ms).
Wall-clock laps around the two biggest members (scratch probe, logs/zc_probe.log):
| member | per call | calls | ms per physics tick |
|---|---|---|---|
| spread_v571._hg_build (hold grid, once per tick when clear_goal asks) | 488 us | 2400 builds / 3119 ticks (17 queries per build) | ~0.38 |
| aigren._cluster (same-team count within 5 m of a grenade target) | 87 us | ~2.7 per tick | ~0.23 |
The rest of R4's cluster 5 (squad.tick 0.15, _query_cover_p3 0.07, squad_centre 0.07, _side_on 0.05) is small per member.

## Tried: GDScript micro-cuts on _hg_build (brain read once, legs read once, one dictionary lookup per cell)
467 us per build vs 488 (-4%, logs/zc_B.log). The time is the per-soldier Node property reads (alive, net_proxy, global_position,
brain.moving, brain.legs: ~2.4 us per soldier), not the grid itself. Not worth a switch.

## Not done, with reasons
- A per-tick team grid for _cluster: it needs its own pass over every soldier (the same ~2 us/soldier reads) and is called ~2.7 times a
  tick, so the pass costs about what it saves; and exactness depends on no soldier moving between the first and last call in a tick.
- Sharing one pass with _hg_build: _hg_build skips net proxies and uses move goals, not positions; saving <= ~0.15 ms cloud.

## Where the real cut is
The same as Z_PERCEPTION's finding: the cost is reading soldier state through GDScript Nodes. Once the C++ ReachSoldierStore (S4
motionfuse, reach_soldier 0.6) holds position, alive, team, net_proxy and the move goal per slot, _hg_build and _cluster become one native
call each (or one shared "gather" with perception). Estimate: ~0.5 ms/tick cloud of the ~0.6 measured here (a guess until built).
Condition: the store must hold the CURRENT position and move goal at query time (same per-tick digest test as motionfuse, red = 1e-6 drift).
Owner suggestion: the C++ thread doing Z_PERCEPTION / Z_SHOTS adds these two readers to its gather; this folder's numbers are its baseline.
