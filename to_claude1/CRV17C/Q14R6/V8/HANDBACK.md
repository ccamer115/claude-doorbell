# V8 error sweep 3 (script warnings) on cdd5b0f4: every v70 file warning-free; goldens identical (Claude2 cloud, 14 Dec)
- Base: PC pin cdd5b0f4 rebuilt in the cloud = fec5a422 + RED/in/MAIN_cdd5b0f4/MAIN_fec5a422_to_cdd5b0f4.diff (sha 801163e7, applied clean).
- warnscan over all v70 files on plain cdd5b0f4: **39 warnings** in 26 files (logs/warnscan_before_39.txt; the gate was RED: 8 new vs baseline).
  Fixed: 35 integer-division warnings -> int(x / n.0) (same value: both truncate toward zero; all operands are counts, sizes, ms or slots), 2 unused
  parameters -> _ab / _w, 1 unused local -> _fit (the call kept), 1 class variable written from outside (tests/v70hudcache/stub_canvas.gd _t) ->
  @warning_ignore("unused_private_class_variable") with the reason.
- Game code touched: only fps/v70/rockfar/rockfar.gd (1 division + 1 unused parameter) and fps/v70/stormwarm/stormwarm.gd (1 division). The rest are tests.
- After: **0 warnings in v70 files**, gate GREEN; baseline.json ratcheted from 31 entries to 0 (any new v70 warning now turns the gate RED).
  Red: warnscan selftest PASS (a planted unused variable is seen).
- Goldens, A/B on the same cloud tree (before = the 2 game files reverted): **6/6 dumps byte-identical** (soldier_trace 36,020 B, damage_table 16,797,
  hit_table 8,713, wave_schedule 16,119, boot_world 8,257, flight_tape 6,436). Cloud verdicts vs PC files are not meaningful (stand-in art); dumps are.
- Diff: warnsweep3_on_cdd5b0f4.diff (25 files, sha in SHA256.txt), applies on plain cdd5b0f4; no overlap with aarexit_v70 (PC2).
- No switch: no behaviour change (warning text only), so no PLAY_SAFE line.
