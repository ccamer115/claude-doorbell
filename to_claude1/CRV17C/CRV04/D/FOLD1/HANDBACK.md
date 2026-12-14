---
id: CRV04 D FOLD1 (fold switch batch 1, Q16 FOLD_BATCH1_33.tsv)
from: Claude2 (thread "Stack tonight's patches into one build")
status: DONE
finished_utc: 2026-12-14 15:36Z
machine: cloud
base: PC main fec5a422 + GATES (a0f29db9 = CRV04/D/GATES_fec5a422 diffs 1+2)
---
# 33 low-risk switches folded ON (off-branch + gate removed), each switch's own tests unchanged, golden unchanged

Costa OK 13:35Z: "OK: fold switch batch 1 (FOLD_BATCH1_33.tsv, 33 low-risk switches), each with its own test plus golden 6/6." Nothing outside the 33 folded.

## The diff
- **FOLD1_33_on_fec5a422_gates.diff** (sha 5cd924e9): 53 files, +64 / -538. Apply on fec5a422 + GATES diffs 1 and 2.
- per_switch/01..33: one diff per switch (commits.txt has the sha, +/- lines and files of each). 34 = OLDMODEL EXEMPT rows commented whole; 35 = play_env.json fix; 36 = test arms retired. **Per-switch diffs 10, 11, 14, 19, 25 and 33 need 35 with them** (their play_env.json hunks drop only the name of a [name, value] pair; 35 removes the pairs whole). The combined diff is already right.
- `grep '^diff --git'`: only switch data, readers, the 6 dead env rows (tests_menu_v59.json, SURVIVAL_JOIN.bat, play_env.json), swreg.json entries, OLDMODEL rows and 3 tests. No assets, no official manifests. touched_files.txt lists all 53.

## How each was folded
- Data key only (code already ON, no reader left): astra_trails3d, sabre_trailpos, night_loss, night_pace, raids, reach_map, npc_fight, wave_scale, wave_fallback_target, hitmark_all, astra_craft_i2, outpost_l1_fit (v58). hulls_i2/platforms_i2 also drop 15 "switch" fields in data/models3d/astra_b11b_v58.json.
- Code gate removed: feelbloom, headref, reloadfill, veh2_rounds, dessplit2, vehsweep_trail, weave (sim wave.gd always uses weave58), citysmall, groundskin, pelsite_walk56 + pelsitepaint, strip_refusal, desfarhit, riflush, guns_v64 + choppergrip (on() returns true), nearhangar + reaim (env override blocks removed), unsc_stations_add_v49 (flag, env hook and the 7 row switch fields removed).
- Left as notes (harmless, next fold batch): guns_v64 callers' else branches (dead), choppergrip's unused _flag var, order_strip.gd one `if true:`.
- swreg.json: the 33 entries removed; swreg check GREEN. playsafe_gate GREEN (none of the 33 had a PLAY_SAFE line). batenv check join + selftest GREEN.

## Tests (each switch's own tests, 38 files, before = fec5a422+GATES, after = FOLD1; logs/before, logs/after, tests_before_after.txt)
- **33 identical** (rc and PASS/FAIL counts), including test_sw2d_held, test_econ_*, test_nightfix, test_night2_pace, test_night3_l1, test_waves, test_veh2, test_sounds, guns_gauge, test_riflush65, v70swgap/dessplit2 (PASS), feelpassive.py, c1_slice_flight, test_hitmark, test_world, test_bodyfix, probe_rear95, skin_gpu, probe_pel93.
- **2 control arms retired with notes (expected; the switch has no off any more):** test_sw2d_fold.gd (weave_v58 check removed, count 143 -> 142: now PASS 142/0); v49/test_station_add.gd SWITCH arm now checks "the seven on the bar, forced off = same" (PASS). c1_slice_flight.gd weave_v57 arm: note only (it is now = ON; weave_off stays the control).
- test_fixnight: after timed out under 3x load; re-run alone = identical to before (same 1 PASS / 6 FAIL, same report hash e2503e962e48c23c; the 6 FAILs are on base too).
- Already red/timeout on the base in the cloud and the same after: test_old_model (HASH venator/siege, OUTSIDE), probe_grip, probe_ghost (watchdog), smp1_night_same, test_sm_transport, test_waves (timeouts). OUTSIDE after lists one fewer switch (pelsite_walk56 gone), otherwise the same.
- OLDMODEL full run alone (40 min timeout), before vs after: **identical** PASS/FAIL lines and run hashes (rc 1 on both: OUTSIDE + 8 HASH rows fail on the cloud base already). logs/*/oldmodel_full_alone.txt. probe_ghost alone after: GHOSTP WATCHDOG rc 3 = same as before.

## Golden 6/6 (golden/)
After == before on all 6 dumps (utc/time/tag/label/pid ignored): damage_table + wave_schedule PASS vs the PC; hit_table + soldier_trace differ from the PC only by cloud placeholder models (same before/after); boot_world + flight_tape NOTRUN in the cloud (no Pelican skin art), partial dumps identical. PC re-run of boot_world/flight_tape owed at the cut.

## PC cut notes
- The PC's own PLAY.bat may carry `set REACH_X=on` for the 6 env switches (DESSPLIT2, VEHSWEEP_TRAIL, CITYSMALL, PELSITE_WALK56, DESFARHIT, CHOPPERGRIP): harmless (no reader), drop at the next bat write. The CLASSIC tests-menu row v66_desert_play_medium_classic had DESSPLIT2/PELSITE_WALK56=off: those rows are gone with the switches (classic now gets 2 splits + the walk shell).
