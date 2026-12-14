# fire_lanes_v55 removal diff: PREPARED, HELD (2026-12-14T17:19Z, date -u)
Ruling: Claude1 16:50Z "8-13: prepare removal diffs, but hold them." Do NOT stack until released.
- Diff: fire_lanes_v55_REMOVE_on_fec5a422_HOLD.diff (sha256 495bfff2..., 26 files, +12/-1119), git apply --check OK on clean fec5a422.
- What goes: sim/operational/ai/fire_lanes_v55/ (guard + loader), data/combat/fire_lanes_v55.json, tests/v55 test_firelane/test_nosuppress/print_firelane_cost, the V55 FIRELANES block of ci/verify.sh, the OLDMODEL put-back row, swreg entry. fire_lines_v551 rule.gd OFF path now returns the wish unchanged (was LanesV55.steer, itself OFF = unchanged). ship.gd preload const + comments. tests/v55/firelane_rig.gd KEPT (v55_1 tests use it), only its two guard preloads dropped. v55_1/v56_1 tests: LanesCfg force(false)/reset lines dropped; FIRELINE2-OFF keeps the "wish back to the bit" check, drops the V55-guard comparison; print_fireline_cost drops its V55 arm.
- Loader default check: fire_lanes loader missing flag -> false; play value was OFF; fire_lines_v551 OFF path was already "unchanged" because the guard was OFF. Removal = today's behaviour exactly.
- Checks (cloud): parse check bad=0. test_linesuppress after: 4/4 PASS. test_fireline2 after vs base: identical (10 PASS; SEEN + FEWER FAIL on BOTH in the cloud, ray-seconds 0.0 either way): logs here.
- Left as history: tools/v55_switch_walk.sh, v55_1_switch_walk.sh still name REACH_FIRE_LANES_V55 (no-op env now). The V55 replay walk can no longer reproduce the V55 golden.
- No PLAY_SAFE line.
