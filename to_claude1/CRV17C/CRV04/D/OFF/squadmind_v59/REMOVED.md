# squadmind_v59 proof REMOVED (2026-12-14T17:01Z). LAND
Ruling: REVIEW_STACK/COORD_COSTA_ASKS_RULINGS.md item 3 (16:50Z): keep today's soldiers and remove the proof brain.
- Diff: squadmind_v59_PROOF_REMOVE_on_fec5a422.diff. 35 files, +44 / -2,378. apply-check is OK on clean fec5a422.

## What is removed
- The switch: the squadmind_v59 data flag, its swreg entry, and loader on(), case_id() and case_doc().
- The proof's data: values case, seed, cases, covenant_release_s and perf.
- The Tests row "Squad fight (V59 proof, not finished)" and its card.
- The proof's build: setup.gd is cut down to _slot_exits(), which the alarm, floorwalk, mainwave, idle_r7, p607 and spikes gauges and tools still use. The director's claim hook is gone.
- The perf levers: perf.gd and soldier.gd's half_motion hook. The V61 perf_v61 half-rate legs are kept.
- In mind.gd: attach() and think_s are removed. live_v60() is now the main-wave switch alone.
- The dev top-down map: client squad_devmap_v59.gd, devmap_rows.gd, its dev-panel button and the backslash key, tests/v59/test_squadmind_devmap.gd and its 4 verify.sh rows.
- squad_v58's door log append, which was proof-only.
- 5 dead proof tool scripts that preloaded removed files.
- The alloff env lines and the test_old_model key.

## What stays
The squad mind (mind.gd) as the main wave's squadmind_main_v60, values.mind, unwedge_all_v59 (ON), track.gd and prof.gd.

## Loader-default check
The v59 squadmind loader defaults a missing flag to OFF, and the data value was OFF, so play is unchanged. The removed on() had no callers left.

## Checks
- Hangar fight A/B (tests/merge02/fight_harness.gd, 20 s, seed 1): the AI log is byte-identical to base (1,556,644 bytes).
- Parse check: 13 changed scripts load.
- TESTSV59 (tests/v59/test_tests_menu_v59.gd, retargeted):
  - ROW: the proof row is gone and the Banshee row is checked. PASS.
  - LAUNCH: the Banshee env is set at spawn. PASS.
  - ONLYROW: no squadmind_v59 anywhere. PASS.
  - FIRST and CARD FAIL identically on base fec5a422 in the cloud (missing card pictures). Pre-existing, not from this diff.
  - Reds: nov59 makes ROW and LAUNCH FAIL; noenv makes LAUNCH FAIL.
- PLAY_SAFE: no line existed. Drop REACH_SQUADMIND_V59 from any bat that still names it.
