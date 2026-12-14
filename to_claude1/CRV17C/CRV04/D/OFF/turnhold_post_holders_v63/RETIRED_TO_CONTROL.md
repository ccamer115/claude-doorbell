# turnhold_post_holders_v63 retired to a test-only control (2026-12-14T16:56Z). LAND (no hold)
Ruling: REVIEW_STACK/COORD_COSTA_ASKS_RULINGS.md item 5 (16:50Z). Play is unchanged.
- Diff: turnhold_post_holders_TO_CONTROL_on_fec5a422.diff (5 files + gauge). apply-check is OK on clean fec5a422.
  - Removes the data flag (data/v63/turnhold.json) and its swreg entry.
  - The loader gets control_post_holders(), which reads REACH_TURNHOLD_CONTROL=postholders and sits under the master, as the flag did.
  - commit.gd asks the control.
  - The stale key in test_old_model is dropped.
- Loader-default check: the v63 turnhold loader defaults a missing flag to OFF, and OFF was the data value, so play is the same even before the control.
- Gauge: tests/v70turnhold/g_posthold.gd. PASS 4/4. Red --control=flagback (reads the retired flag the old way with the old env on): PH-3 FAILs.
- A/B: the hangar fight (tests/merge02/fight_harness.gd, 20 s, seed 1) AI log is byte-identical with and without the diff (1,556,644 bytes).
- PLAY_SAFE: no line existed and none is needed.
