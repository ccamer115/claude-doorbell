# Q28 re-check on main fec5a422 (cloud, 15:53 Z 14 Dec 2026, R3 re-check thread). Fiction: a video game. Nothing pushed.
Tree: copy of fec5a422 (imported), each diff applied with `git apply` (both apply clean, neither is on fec5a422 yet). Godot 4.7.2 linux. Logs: Q28/fec_logs/.

## n60 basegunsnd_v70_on_3b73c817.diff (sha256 6c5e8a74..., 9 files) -> still DONE, applies clean on fec5a422
`GODOT=... bash tests/v70basegunsnd/run_gauge.sh <tree>` (headless, --audio-driver Dummy):
- ON: `BASEGUNSND: PASS (0 fail rows)` (BGS-SITES/FIRE/HIT/NEAR/FAR PASS; 0 m -18.0 dB, 500 m -44.0 dB, 2000/5000 m SILENT; both voices AudioStreamPlayer3D)
- RED REACH_BASEGUNSND_V70=off: `BASEGUNSND: FAIL (2 fail rows)` (BGS-HIT: burst voice 2D; BGS-FAR: -18.0 dB at 500/2000/5000 m)
Same as on 3b73c817. PLAY_SAFE: `set REACH_BASEGUNSND_V70=off`. PC owed: listen check (n60.md).

## n57 deathsnd_v70_on_3b73c817.diff (sha256 7cdc66de..., 5 files) -> still DONE, applies clean on fec5a422
`VK_ICD_FILENAMES=/opt/lavapipe/lvp_icd.json xvfb-run -a godot --audio-driver Dummy --rendering-driver vulkan --resolution 640x360 --path . -s res://tests/v70deathsnd/probe_deathsnd.gd` (~8 min each):
- ON: `DEATHSND: PASS (0 fail rows)`, exit 0. PROBE-SEES PASS (8 planted plays read FAIL); DS-FOOT 0; DS-FALL 1; DS-STEP 1; DS-FIRE 0 (60 muted); DS-CRAFT-AIR/CRASH/VEH 1 each.
- RED REACH_DEATHSND_V70=off: `DEATHSND: FAIL (3 fail rows)`, exit 1. DS-FALL land 361 + gear_creak 361 (60/s); DS-STEP step_metal 360 (60/s); DS-FIRE player_shield_hit 60 (11/s).
Same counts as on 3b73c817. PLAY_SAFE: `set REACH_DEATHSND_V70=off`. PC owed: listen check (n57.md).

2026-12-14 15:53Z Q28 fec5a422 re-check: n60 basegunsnd ON PASS / off FAIL 2 rows; n57 deathsnd ON PASS / off FAIL 3 rows; both diffs apply clean on fec5a422, not yet on main.
