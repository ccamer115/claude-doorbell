# CRV17C F10: the static _cid "craft being stepped" globals (Claude2, cloud, 13 Dec 2026)
Fiction: a video game.

## Finding: partly refuted, three stale reads fixed
- **No re-entrancy bug in today's game.** Physics runs on the main thread (project.godot has no physics-thread setting). Every place that swaps `FF._cid` puts it back on all paths: stallflight.travel() saves and restores it, and so does rolltakeoff._roll(), with no return or await in between. boost._height_k() saves and restores `SF._cid`. Nothing steps a second craft in the middle of another craft's step.
- **What is real:** `_cid` is left holding the LAST craft stepped. Three reads ran with that stale id instead of their own craft's:
  1. `stallflight.applies(c)` read `desert_only` before `_cid` was set to c (boost.gd also calls it).
  2. `stallflight.own_stall_mps(id)` ignored its `id` and read `_cid`'s row.
  3. stallflight.travel()'s stall warning (`FF.stall_level`) ran after `FF._cid` had been put back, so it read the previous craft's freefall row.
  Also, `freefall.rates()` and `motion()` (dead-stick craft) set `FF._cid` and never put it back.
- With **today's data** none of these change a number: no craft row has `desert_only`, `stall_deg` or `warn_frac`, and the only caller of own_stall_mps passes `_cid`. They become wrong-craft bugs as soon as a row gains one of those keys.

## Fix (switch perid_v70, default ON in data/v70/crv17b_c2.json)
I did not do a full per-instance refactor, because `val()` is called 91 times in the 3 files. Instead, each read that is not the stepped craft's now names its craft: the new `SF.val_for(id, k, d)`, applies() reads by `c.actor_id`, own_stall_mps uses `id`, the stall warning reads under the craft's own id, and `FF.rates/motion` put the old `_cid` back when they finish. The OFF path is the old code.

## Checks
- Gauge `tests/v70perid/g_perid.gd` (headless --script, gauge rows laid over the data in memory only): **PASS 0 bad** (gauge_on.log).
- Red `REACH_PERID_V70=off`: **FAIL 5 bad**, rc 1 (gauge_red_off.log).
- F9 gauge still PASS on top.

## Apply
`git apply perid_v70.diff` on bf805d75 (= d6463108 + F9 foldforce). It needs F9 first, because both add one key to data/v70/crv17b_c2.json. It doesn't touch net.json, world.gd or the bats.
