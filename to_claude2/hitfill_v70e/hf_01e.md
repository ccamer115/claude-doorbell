# hf_01e - HITFILL_V70 rev e: hf_01d + Gemini REVIEW_1 points, on main ed0cec89 (Costa OK 13 Dec 13:07Z)
Base: main ed0cec89 (soldier.gd, soldier_hits.gd, hit_box.gd, world.gd, the 3 tests are unchanged since b0b31650; checked by mtime on the integration tree). Replaces hf_01..01d: reset lane/hitfill to current main, copy the 9 files from hf_01e_files. If g16b lands first and touches any of them, re-apply the marked "# V70 HITFILL" lines by hand (diff HITFILL_V70e.diff).

## Rule (same as hf_01d)
- Extra boxes (hit_box.fill) on cov_elite: Chest, Neck (torso), FootL, FootR (leg).
- soldier_hits._box_ray: an extra box is taken only when the ray finds no standard box; and on a segment with no world hit, only if no standard box of that soldier lies within 2.5 m past the segment's end (padded 0.05 m for arcs): a stepped shot then reaches that box next tick exactly as with the switch off. shape()/blasts skip extra boxes.

## REVIEW_1 points folded in
1. Stepped projectiles (director.gd:678 bolts, sqarrive, baseguns.gd:110 turret rounds/shells/missiles, lightbolt, combat.gd craft bolts, vehicle_v58 shells, grenades): all go through SoldierHits.ray per tick, so the look-ahead covers them; baseguns.gd:110 confirmed = SoldierHits.ray(space, q). Gemini's "promote to the standard box now" option was NOT used: it would land hits one tick early and change OFF-identical traces; returning no hit this tick keeps them identical.
2. No new REACH_ name (R-T30-28): hitfill.gd reads data only. OFF arm for checks = set data/v70/hitfill.json "hitfill_v70": false (no env). switch_count.json unchanged; rv_05 should stay as main. PLAY_SAFE.bat can't turn it off (no env); fallback = data flag false or the previous build.
3. LAN host world.gd _hit_check: target top = max(2.4, victim def.height_m + 0.15) (Highborn 2.6 -> 2.75 m; was a flat 2.4, rejected upper-hump hits). Other types unchanged (all <= 2.25 m +0.15 < 2.4).
4. Unit tests counting boxes now count standard boxes only (filter fill): tests/v58/test_covkit.gd (count + centre-ray loop), tests/merge02/test_soldiers.gd (BODY count), tests/v66skin/probe_skin2.gd:178 (S2-SETUP). test_astra7 / test_soldierkit are UNSC only: untouched. (test_covkit's HEIGHT check reads get_child(0) as CollisionShape3D, which HitBox no longer has since 6a: pre-existing, not touched.)
5. Speed: _box_ray skips extra boxes entirely once any standard box has won (before exclude/affine_inverse).
Not changed (noted): rifle.gd 2-ray aim clamp edge (aim ray takes Chest only when it finds no standard box on the whole aim line; then OFF would have hit nothing on that line either); REACH_HITS_SHADOW runs will log diffs where an extra box catches a former miss (checks-only tool).

## Cloud proof (cloud_test/t4.gd with the real soldier_hits.gd / hit_box.gd / hitfill.gd of this package)
329,751 paths (3 bodies x 3 poses x 3 views; hitscan, bolt 40 m/s, round 300 m/s, slow 6 m/s stepped at 1/60 s, grenade arc 15 m/s; sphere shapes on a 3D grid): standard-hit changes 0 on every path; new miss -> extra: hitscan 2,953, round 2,860, bolt 2,276, grenade 2,072, slow 2,031. Identical to hf_01d's numbers.

## PC steps
1. Copy 9 files, SHA check, parse check all 7 .gd, bot check 0 SCRIPT ERROR.
2. Golden OFF (data flag false): 6/6 identical to main.
3. hf_01c probes ON vs OFF (single rays, blasts, stepped bolts / turret rounds / grenades / shells per rank and view; idle + aim/crouch if cheap): every standard-zone hit identical; only miss -> Chest/Neck/Foot.
4. Unit tests test_covkit, test_soldiers, probe_skin2 green with ON (and OFF).
5. LAN: net_core/surv_pair as main; if a joiner probe exists, an upper-chest Highborn claim at 2.5-2.7 m is accepted.
6. Golden ON -> report for RR-HF1 (Costa via coordinator). Then lane-hf-1 / land-hf-1. No PLAY_SAFE line, no ledger change.
