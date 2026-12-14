# Q28 n48 v2 (16:18Z 14 Dec): FOLDED into sootshare_v70 (one switch, one cache). sootshare2_v70 is WITHDRAWN: no new switch, no new PLAY_SAFE line.
- Why fold: sootshare_v70's plain (material, k) cache does hit for untagged materials (its own gauge ri_sootshare SS-1), but never on a real crumpled
  wreck. The lineage key is now part of sootshare_v70: fps/v70/sootshare/lineage.gd (on = sootshare_v70 flag), red = existing line set "REACH_SOOTSHARE_V70=off".
- Diff now SOOTSHARE_LINEAGE_on_fec5a422.diff (5 files, sha256 cc02a88a...; no data/swreg change). Clean worktree of 59058ca9: lineage gauge
  tests/v70sootshare/g_sootlineage.gd ON PASS (copies [66, 4, 4], _soot 5.2 / 2.7 / 2.2 ms), off FAIL ([244 x3], ~11 ms); old gauge ri_sootshare ON PASS / off FAIL;
  boot_world ON = off = earlier dump (cmp).
- Ground-roll part of the first death (cloud profile): _crush with stand-in soldiers costs 0.37 ms per call at 100 soldiers, 0.75 ms at 200
  (tests/v70crushbench/cb.gd, nobody crushed), so the loop is NOT the PC's 14-24 ms. That time must be in what it triggers (crushed soldiers'
  take_damage deaths, a light-vehicle crush) or in hulldmg apply_area (11.3 ms: squash + darken once per part + ffx02 dark texture), which gdprof
  lumped as "self". Not cheap to fix blind, so NO change. PC row named: CRASH-ROLL-SPLIT, Tue 15 Dec, first PC slot: rerun g19fix_02 F windowed
  (surv_death.gd, REACH_CRASHPROF=on) with gdprof listing the children of mgr._crush / _tick_roll / hulldmg.apply_area on the Cicada 0 ground kill;
  decides whether a crush-death or darken-share fix is next.

(Original v1 text below; its sootshare2_v70 switch, data file, swreg entry and PLAY_SAFE line are superseded by the fold above.)

# Q28 n48 DONE: sootshare2_v70 ON, cuts the wreck soot cost behind the first-explosion hitch (16:15Z 14 Dec, cloud). Fiction: a video game. Nothing pushed.
Costa's G19 n48: "Hitching again, I believe at the first explosion of the enemy ship. The second one, not so much."

## Cause (PC g19fix_02 F, measured windowed; NOT a shader compile)
All the extra ms are CPU in the physics step (draw flat 4-6 ms). On the death frame: the wreck build _to_wreck 22-37 ms, of it _soot 11.7-18.4 ms,
with 244 new soot material copies on EVERY wreck (soot_made 0 -> 244 -> 488 -> 732), so sootshare_v70 never shared. Why (found here): the wreck's hull
surfaces carry the craft's own per-part copies from hulldmg.gd _darken (each crumpled part duplicates its material, dup of dup as hits land),
copied onto the wreck by apply_to_model. sootshare_v70 keys by material instance id, and every craft brings fresh ids.
The first death is worse because the Cicada dies rolling on the ground (its own roll/crush tick + bigger blast land in the same step); that part is
the crash lane's design and is NOT changed here.

## Fix (switch sootshare2_v70, default ON)
- hulldmg _darken tags each copy with its root material and total darken factor.
- mgr _soot keys a tagged copy by (root, factor snapped to 0.05, soot k) and builds the soot copy from the root. Untagged materials keep the old key.
- Look: max colour change vs the old exact soot 0.011 (on 0..1) in the gauge.
- Diff SOOTSHARE2_on_fec5a422.diff (6 files, sha256 039cdce1...): new fps/v70/sootshare2/sootshare2.gd + data/v70/sootshare2.json, 1 hook line in
  fps/v66/crash/hulldmg.gd, preload + key/build lines in fps/v66/crash/mgr.gd _soot, swreg entry, gauge. Applies on clean fec5a422 (59058ca9).

## Checks (cloud, Godot 4.7.2 headless, clean worktree)
- Gauge tests/v70sootshare2/g_sootshare2.gd: a stand-in Cicada (244 surfaces, 5 shared materials, crumpled 1-3x through the REAL hulldmg _darken)
  sooted by the REAL mgr._soot, 3 wrecks. ON: soot copies per wreck [66, 4, 4], _soot 6.2 / 1.7 / 1.7 ms. PASS 4/4 (SHARE, LOOK, PLAIN, WIRE).
- RED REACH_SOOTSHARE2_V70=off: copies [244, 244, 244] (the PC's exact count), _soot 13-16 ms each. SHARE FAILS.
- golden boot_world ON vs off: byte-identical.
- Cloud ms are a stand-in model, not the game. PC row owed: the g19fix_02 F windowed run (surv_death.gd + REACH_CRASHPROF=on), Cicada 0 / 1 death
  frames ON vs REACH_SOOTSHARE2_V70=off; expect soot ms down on every wreck and soot_made no longer +244 each.
- Not addressed: the rest of _to_wreck (~14 ms untimed by CRASHPROF on the ground kill) and the same-step roll/crush tick. Next step if the PC row
  still shows a hitch: split _to_wreck further.

## PLAY_SAFE
set "REACH_SOOTSHARE2_V70=off"
