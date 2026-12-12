# Gemini C++ patch review, 12 Dec 2026 (read-only; C++ parts only). Fiction: a video game.

**Source reviewed against.** DLL_2026-12-10\native_src is on OneDrive/PC only and is not in the cloud. I used the cloud copy of the same C++ lane: /mnt/project-files/J-20261128-103_native.zip, cppsoldier_native_src.zip (29 Nov).
- Gemini's patch states that nav_grid.h/.cpp and soldier_store.h/.cpp in DLL_2026-12-10 are byte-identical to v66_lane_CPPSOLDIER\native\src. Every "Current" block it quotes for those four files matches my copy line for line.
- capsules.cpp in my copy is 174 lines, the same count Gemini cites for 12-10.
- **One-line check for the PC:** fc /b each of the 5 files in DLL_2026-12-10\native_src against the 29 Nov copy before applying. If any differ, this review does not cover that file.

## PATCH_CRASH_SAFETY.md, section 1 (C++ bounds checks)
| Change | Verdict | Why |
|---|---|---|
| 1A nav_grid.h `valid_cell()` + guarded `open()` | **apply as is** | It only adds early returns: out of range counts as closed. The open-cell result is unchanged for valid cells. |
| 1B-1 `cell_astar`: valid ia/ib, cost_ size check, box clamped to the grid | **apply as is** | Out-of-box cells already go through the g_out/done_out side maps (nav_grid.cpp:62-73), so clamping a box that sticks past the grid edge cannot index out of range. Paths are unchanged for in-grid boxes. |
| 1B-2 `sector_links`: same guards, drops invalid want_cells, W/H check | **apply as is** | The original had no `W<=0` check (a reversed box made `W*H` negative, which became a huge size_t, so the vector alloc threw). This is a real crash fix. Results are unchanged for valid input. |
| 1B-3 `line`: valid ia/ib | **apply as is** | Pure guard. |
| 1B-4 `nearest_open`: valid i, lab_ size, max_r clamped to n | **apply as is** | Pure guard. The radius clamp to n cannot change a result, because no ring past n is in the grid. |
| 1B-5 `graph_search`: offs/edge/node range checks, cost-array length checks, broken-chain unwind guard | **apply as is** | Same search order, tie-break `(tot == best_total && cur < best_end)`, dead-edge key `(cur << 32) \| nb` and heuristic as the original (nav_grid.cpp:245-312). The original unwind `while (c2 != -1)` could loop forever on a bad `came` chain; the new loop is capped at nn. `goal.empty()` returning early only skips a search that could never succeed. |
| 1C soldier_store.h: `gen_` uint16 -> uint32, `valid_slot()`, guarded `mark()` / `put()` | **apply as is** | Events already carry gen as int32 (soldier_store.cpp:74, 83), so widening changes no wire format. gen_of() returns int64. |
| 1C soldier_store.cpp `add()`: re-add of a live id frees the old slot first; validated free list; gen wrap skips 0 | **fix** | (a) New slots now start at **gen 1** (`gen_[s] = 1u`), where the original starts at 0 (grow() resizes with 0, soldier_store.cpp:54) and only reuse bumps it. Any gauge or GDScript that checks gen 0 for a first use, plus Gemini's own test ("70,000 cycles -> 70001"), depends on this. Keep 0 for a fresh slot and drop the `=1u` line, unless someone shows a reader needs gen != 0; then the test wants 70000. (b) Freeing on a duplicate add is a behaviour change: before, the old slot leaked and slot_of_ was overwritten. It is the right call, but if the old slot was still alive it vanishes with no kill event (kind 2, which only kill() pushes, soldier_store.cpp:78-84), so an event listener never hears that it died. Call kill(id) before free_slot(id) in that branch, or note that it's intentional. |

**Test idea (Gemini's): good. Add a red control.** Run the same fuzz calls on the unpatched DLL. They must crash or misbehave: reversed box on sector_links, `nearest_open(-99999,...)`, `graph_search` with a bad `dst`. Otherwise the test proves nothing.

## PATCH_CAPSULES_WIRE.md, section 1 (capsules.h / .cpp)
| Change | Verdict | Why |
|---|---|---|
| `set_bodies_xf` (13 floats/body, full Basis) + legacy `set_bodies` converted to a yaw Basis | **apply as is** (C++ only) | The legacy conversion matches the original turn exactly. Original: x' = c·ax + s·az, z' = -s·ax + c·az (capsules.cpp:98-101). New: B.x = (c,0,-s), B.z = (s,0,c), which gives the same numbers. |
| Exact ray-capsule entry + normal inside the shared `_trace` used by **both** `ray()` and `ray_ex()` | **fix** | Legacy `ray()` results change. Today `t = s - sqrt(r² - d²)` (capsules.cpp:107-109). With exact entry, `t` differs on oblique shots, and where two capsules overlap the nearest part can change (e.g. head vs torso). That is a hit-result change behind no switch, and the CPPSOLDIER gauges compare against the current numbers. Keep `ray()` bit-identical (old math) and put the exact math only in `ray_ex()`, or gate it behind a switch with a red. Also confirm a start point inside a capsule returns t = 0, as the old `max(0, s-back)` did. That case wasn't checked in the patch. |
| Broadphase early-out `along - rad > best t`; crouch clamped 0..1; default `rad` 1.2 -> 1.25 | **apply as is** | The early-out only skips bodies farther than the current best. The clamp is a guard. `rad` is overwritten by set_kind(), so the default never acts. |
| `ray_ex` with a skip list | **apply as is** | New method; no caller yet. |
| Sections 2-3 (soldier_hits.gd, removing LAYER_HIT bodies and HitRigV63) | **not reviewed here** | This is the Step 6a feature itself (GDScript, every shooter path), not a safety patch. It needs its own job with REACH_CAPSULES_SHADOW numbers and is too big for a light-usage pass. |

## DLL build
I did not build one. The real 12-10 source isn't in the cloud, and the weekly usage stop is near. The bounds-check part (section 1, with the 1C gen fix) can be built on the PC from DLL_2026-12-10\native_src as a no-switch DLL. When swapping, keep the extension_list lines (reach_soldier, reach_ai, reach_sight), as for every DLL swap.
