# WEAK4 P3 tickloads: 76 per-tick load() calls now go through PerfLoadV70.ld (15 Dec ~08:35Z, cloud)
- What: every `load("res://...gd")` written directly inside tick / _tick* / _process / _physics_process (top level or inner class) in fps/ and sim/
  now calls PerfLoadV70.ld(...) (cached; off = plain load()). 76 sites in 26 files (combat 7, wfxwarm 11, deadstick 6, controller 5, spawnhitch 5, ...).
  A `const PerfLoadV70 := preload(...)` line was added where a file lacked one.
- Switch: rides perfload_v70 (ON). No new switch, no new PLAY_SAFE line: REACH_PERFLOAD_V70=off already puts plain load() back.
- Gauge (static): tests/v70perfload/scan_tick_load.py  PASS = 0 sites (measured: 0).
  Red: pre-change tree = 75 sites FAIL (measured, git stash); `--plant` adds a fake tick() site = FAIL (measured).
- Gates on the tree: warnscan 0 new in fps (7 = the known tests/ warnings fixed by the WARNSCAN_40C diff), parse errors 0;
  ticklint rewritten baseline (423 -> 375 rows, 446 sites), check GREEN, --plant RED; growscan GREEN; scan_perframe_load PASS; deadcode PASS; u5scan GREEN.
- ms saved: not measured here (guess). Each skipped load() is a cache lookup in Godot's ResourceCache (~1-3 us each); combat/controller sites run per soldier per tick.
- Diff: tickloads_on_40c89b29_S3_RED40C_tunebake.diff (sha256 8de1e390...). Applies with or without stepphases (checked). Touches no director.step code, so it sits fine next to systick.
- PC row: none needed beyond goldens A/B (behaviour is unchanged while ON: same resource handed back).
