# NATIVESTORE step 1 (15 Dec ~10:40Z, cloud): can ReachSoldierStore be kept EXACTLY current mid-tick? Measured, nothing shipped. Fiction: a video game.

## What I measured
Tree: v7e + S4 + U4 + hitnative. Fight: tests/v70hitnative/hit_fight.gd, 200 soldiers, des_skirmish, 5 s warm-up + 20 s.
Probe (scratch, reverted): at every 7th SoldierHits._box_ray call, compare each soldier's store row (body_pose, alive) with its node
(global_position, alive). 1,839,482 soldier checks.

| store write points | position mismatches | alive mismatches |
|---|---|---|
| today (end-of-tick sync_nodes only) | 2,181 (0.12%) | 132 |
| + write-through after EACH soldier's own tick (both director loops) | 113 | 132 |

- Most rays (bolts, after store_end) already see a current store. The mismatches come from rays fired inside the soldier loop.
- The 113 that remain are live soldiers moved outside their own tick, by 0.4-0.45 m. The cause is the spacing pass (_d70_spacing: _relax_spacing + spread), which runs after store_end and before bolts.
- The 132 alive mismatches are soldiers killed mid-tick by an earlier soldier's shot. The store only learns about the death at the next tick's store_sync.

## What "current" needs (spec for the build)
1. One native `ReachSoldierStore.sync_one(node, slot)`, called after each soldier's tick (both loops: soldierclock30 and plain).
   - Better: set the kernels' store (set_store already exists) so motion_fused / legs_walk write the walker's body for free, and call sync_one only for soldiers that did not walk.
2. A sync after the spacing pass, either only for the soldiers it moved or a full sync_nodes.
3. `kill()` at the death point (soldier.gd:380 `alive = false`), not at the next store_sync.
4. Sync after CrewV58.step for seated soldiers. This was not covered in des_skirmish (no vehicles): a vehicles fight must be in the verifier.
5. A verifier gauge, `store.verify(nodes, slots)`, giving pos/alive mismatches at every reader call. It runs in gauge mode only and must show 0 across des_skirmish, a vehicles fight and a LAN pair. Its red is to drop write point 1.

## Is it worth it, and for whom
- **Hits (my hitnative):** the store could replace the grid build's 200 global_position reads (~0.15 ms/tick cloud) plus the sphere-test reads. But write-through costs about one native call per soldier per tick (~0.1-0.2 ms). Net is about zero for hits alone, unless the walker write comes free through set_store.
- **Perception (Z_PERCEPTION FINDINGS):** about 1.4 ms of gather (sight prefix, feet hearing, shot hearing) could read the store, saving ~1.0 ms/tick cloud (their guess). Their step 2 stopped exactly on "store synced at end of tick". This table shows which write points make it current.
- **Cover (Z_COVER):** _hg_build + aigren._cluster, about 0.5 ms. This also needs net_proxy and move goal in the store (not there today).
- **Recommendation:** build write points 1-5 together with the perception reader, because that is where the payoff is. Hits then switch their grid build to the store for an extra ~0.1 ms. Building the store alone ships cost without a reader.
