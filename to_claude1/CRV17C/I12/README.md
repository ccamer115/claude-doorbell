# CRV17C I12: switch-gap closure, PARTIAL: 4 of the 15 asked gauges + a status for all 64 (Claude2, cloud, 13 Dec 2026 ~18:35Z)
Fiction: a video game. Test code only (tests/v70swgap2/), a small diff on v3. No game code changes.

## Gauges with a red, seen failing (runs.txt; tree 8d973774 + I5 v3)
| switch | area | gauge | ON | red |
|---|---|---|---|---|
| crashctl_v66 (a disabled craft can't pull up, can push down) | flight/damage | tests/v70swgap2/crashctl.gd (crash lab rig, real keys, rounds through VEHDMG) | PASS 6/6: S held 3 s loses 79 m (Pelican) / 59 m (Sabre), never climbs; W sinks faster | env off: FAIL (Pelican holds height with S) |
| vehsweep_speed_v66 (Costa's 450 / 370 / 300 m/s) | flight | tests/v70swgap2/vehspeed.gd (the 3 real loaders: tuning build, flyfeel profiles, dropmode) | PASS 9/9 rows | env off: FAIL 9/9 (110/90/60 m/s) |
| bfcamlag_v66 (J-92 #4 Sabre camera jitter) | flight | tests/v70swgap2/bfcamlag.gd (real camera director, 325 m/s, frame time 17<->30 ms in blocks) | PASS: trail swing 0.00 m | --control=off (switch forced off): FAIL 1.97 m |
| wrecknav_v66 (a wreck cuts the nav and is removed when it sinks) | damage/AI | existing tests/v66/crash/test_crash.gd --arm=nav (its own red was a gauge control, not the switch) | PASS | env REACH_WRECKNAV_V66=off: FAIL NAV-ADD, NAV-REMOVE |
Run: `godot --headless --fixed-fps 60 --path . --script res://tests/v70swgap2/<name>.gd` (crashctl needs 1-triangle stand-in GLBs at the 4 gitignored craft model paths in the cloud; the PC has the art).

## Why not 15
The other high-impact switches are blocked by cloud art, not by gauge code. Their probes already have per-switch reds: probe_l2 (leanacc, craftground, craftguns, pelcrab) and test_crash rule/wreck/flare (crashsurv). In the cloud, probe_l2 can't seat a crew (no vehicle art): LEAN reads "seated false" even with the switch ON. test_crash rule/wreck/flare read FAIL with the switch ON (stale against later crash rules, plus stand-in art). So these are **PC rows**, listed in `switch_table.md`. Running each probe with its switch's env off on the PC gives the red at once. The test_crash rule/wreck/flare arms need a refresh first (owed, not done here).

## The other 60 (switch_table.md, generated from C2's list + a code grep)
- **Stale, drop from the list:** zkeep2_v67 (folded into code, no env, no data flag), hovertrim_v68 and tilefast_v66 (data flags inert, as I3 found).
- **ffx02_trebuchet_e2_merge_v66:** no literal reader in any .gd (it may be composed). Check by hand.
- Area split by name: 21 flight, 11 damage/AI, 32 other (desert perf/draw, UI, old v60-v65 ci rows). The flight and damage ones are the PC's first rows.

## Files
I12_switchgap_gauges_on_v3.diff (3 new gauge scripts), runs.txt, switch_table.md, README.md, SHA256.txt.
