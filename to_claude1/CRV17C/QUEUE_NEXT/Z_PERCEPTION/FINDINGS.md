# Z_PERCEPTION, step 1: where perception time really goes (15 Dec ~09:50Z, cloud). Nothing shipped yet.

Tree: v7d + O1 + S4 motionfuse (reach_soldier 0.6). Fight: tests/v70motionfuse/mf_fight.gd, 200 soldiers, des_skirmish, 5 s warm-up + 20 s, fixed 60 fps.
Probe: wall-clock laps inside brain._perceive (scratch edits only, now reverted). The script is in logs/pf_probe_fight.gd and the run log is logs/pf5.txt.

## 1. R4's 2.68 ms was measured with native sight OFF
- The cloud rig loaded **reach_sight 1.1**. SIGHTGATE refuses 1.1 ("needs 1.2+"), so sight ran on GDScript _can_see. R4's profile shows this: _can_see was called 329k times and native sight never ran.
- I built **reach_sight 1.2 for Linux** from the tree source, using godot-cpp c83a6514 and api 4.7.2: reach_sight_1.2.linux.template_debug.x86_64.so here, sha d8f7e69e. With it, sight runs native (native_calls 25,185, gd_calls 0).
- **Same results:** native sight ON and OFF give the same per-tick digest (4cae8d49..., 200 soldiers, 20 s).
- **No speed gain:** perceive ms/tick ON 4.82 vs OFF 4.41 (ABAB x2, noise in both directions). On this fight, native sight buys nothing, because the rays are few (~31 a tick) and the cost is in the gathering.

## 2. Breakdown of _perceive with native sight ON

Cloud ms per tick. The total is 4.22 ms/tick. Probe overhead is included, so read the shares, not the absolute ms.

| part | ms/tick | share | what it is | movable to C++? |
|---|---|---|---|---|
| sight gather (_prefix) | 0.47 | 11% | per candidate: _plain (get_script + crew.riding), chest_pos(), head_pos(), belief los lookup | **yes**, if C++ reads position, crouch and height from the soldier store |
| native see (rays) | 0.43 | 10% | physics rays | no, it already is C++ |
| rest of the vis call | 0.33 | 8% | begin, kern, cfg packing, sight_live checks per call | partly (one call per perceive, not per run) |
| learn / emit / share after vis | 0.16 | 4% | belief writes | small |
| feet hearing (SightN.feet) | 0.51 | 12% | near_nodes over every enemy, per soldier per tick (O(n^2): ~200 x 200 Variant reads) | **yes**, if C++ reads positions from the store |
| shot hearing loop | 0.39 | 9% | shot_events scan, team and range test | **yes** (range filter); blocks() and rng stay GDScript, in the same order |
| enemies_of (cache hit) | 0.38 | 9% | the per-tick cache key (Vector3i + 2 stats.get) and dict lookups, 25k calls | cheap GDScript fix (key once per tick) |
| worker nearest answer | 0.26 | 6% | Brains.nearest | already threaded |
| squad brain answer | 0.29 | 7% | Brains.squad_answer + learn | small |
| aggro, forget, LAN merge, kern, other | 0.68 | 16% | | no |

## 3. What a C++ perception cut can actually save (cloud proxy)
- **One native "perceive_gather" call per perceive.** It reads soldier state from ReachSoldierStore (position, crouch, height, alive, team) instead of calling GDScript per candidate, and does three jobs at once:
  - the sight prefix (chest and head points, the plain-soldier test by script identity, riders excluded);
  - the feet-hearing range list;
  - the shot-event range list.

  Addressable: 0.47 + 0.51 + 0.39 = about 1.4 ms of 4.2 (~33%). After C++ overhead the expected saving is **~1.0 ms/tick cloud** (a guess until built).
- **Bit-for-bit condition (to check first):** the store must hold each soldier's CURRENT position at the moment soldier j perceives. Within a tick, j reads i's new position. If motion_fused writes the store only for its own walk and not for every move (e.g. vehicles, rides, teleports), the gather must fall back to GDScript for those slots. The test is the same per-tick digest as motionfuse (ON = OFF), with a red as a planted 1e-6 drift.
- **Cheap GDScript first (no DLL, bit-exact by construction):** compute the enemies_of cache key once per tick. That saves ~0.3 ms/tick cloud.
- **Not worth doing:** porting learn/emit (0.16) or the rays (already native).

## 4. Proposed order
1. enemies_of key once per tick (GDScript, switch + gauge: digest ON = OFF; red = stale key). About 1 h.
2. Check that the store holds current positions for every soldier slot each step (probe). About 30 min.
3. Build perceive_gather in reach_sight (or reach_soldier, where the store lives), with GDScript fallback when the library lacks it, a digest gauge, a drift red, and the Windows DLL (cloud mingw). About 3-4 h.

**PC row:** AIBUDGET 200 frame A/B (switch on/off), plus the digest gauge on Windows.

## 5. Owed regardless
The PC's real share with reach_sight 1.2 (the cloud only gives a proxy). The R4 cloud profile should be re-run with the 1.2 .so before ranking the other hot spots (#3 shots/hits used the same 1.1 rig).

---
# Step 1 and 2 results (15 Dec ~10:05Z). Verdict: no C++ perceive_gather. It cannot be bit-exact AND fast.

## Profiler re-run with reach_sight 1.2
Godot's profiler is the R4 method (profsrv). The table is logs/PROFILE_200_cloud_sight12.tsv. The cloud art-stub errors inflate the soldier.tick total, so read per-call times only.
- **_perceive per call:** 297 us with 1.2 (31,187 calls) vs 252 us in R4 with 1.1. Native sight does not make perception cheaper here. The profiler is on in both runs, so the ratio holds.
- **Per call with 1.2:**

  | part | us per perceive |
  |---|---|
  | _perceive self | 53 |
  | SightN.vis total | 87 (of which _prefix 39 and native _see 25) |
  | feet (near_nodes) | 39 |
  | Brains.nearest | 18 |
  | begin | 11 |
  | aggro.perceive | 11 |
  | learn | 8 |
  | squad_answer | 7 |

  Movable to C++ in principle: about 110 of 297 us (37%). That matches the step-1 lap probe (~33%).
- **Step 1 dropped:** a microbench of d.enemies_of on the live 200-soldier director gives **0.65 us per call** on a cache hit, i.e. ~0.01 ms/tick. The 0.38 ms in the lap table was probe overhead. Nothing to fix there.

## Store-position probe (the bit-exact condition)
- ReachSoldierStore gets bodies only at the END of the tick: cpp.gd store_end_tick -> sync_nodes. The only other writes are set_body at spawn and set_height.
- Within a tick, soldier j's _perceive reads soldier i's NEW position (i ticked first), but the store still has i's position from the last tick. **A gather from the store is not bit-exact.** It is a snapshot design, like Brains.nearest, which already answers from the worker a few ticks old.
- **Bit-exact alternative:** C++ reads each candidate's live position through the Variant API (as near_nodes / sync_nodes do). That per-node read is exactly what feet already pays: 39 us for ~200 enemies. A live-read gather would move the GDScript loop into C++ but keep the per-node reads, so the saving is small (a guess of 20-40 us of 297, ~0.1-0.2 ms/tick cloud). That is not worth a DLL rebuild, a Windows DLL and a PC row before the 17 Dec lock.

## What would really cut perception (both change the fight, so they need Costa's OK + golden re-record)
1. **Snapshot perception:** feet, sight prefix and shot hearing read start-of-tick positions from the store, the same idea as brainthreads' worker answers. This is one native call per perceive, roughly -100 us of 297 (~-1.5 ms/tick at 200 soldiers, cloud). Soldiers would react to where enemies were up to 1/60 s earlier. soldier_trace and wave goldens move.
2. **Think less often at range:** perceive every 2nd think for soldiers with no enemy within ~60 m (aipulse-style), roughly -30-40%. This is a fight-feel change.

Recommendation: no build now. Put the two options above in front of Costa as a perf call only if the PC AIBUDGET-200 row shows the soldiers' frame time over budget. The PC row that decides it: AIBUDGET 200 with the R4 profiler on the PC, reach_sight 1.2 DLL (tests/v70cppscout + profsrv, see R4 README "Run on the PC tree").
