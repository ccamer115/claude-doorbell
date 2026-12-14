# attack_land_v54 removal diff: PREPARED, HELD (2026-12-14T17:12Z, date -u)
Ruling: Claude1 16:50Z "8-13: prepare removal diffs, but hold them." Do NOT stack until released.
- Diff: attack_land_v54_REMOVE_on_fec5a422_HOLD.diff (sha256 8fc44cca..., 7 files, +10/-40), git apply --check OK on clean fec5a422.
- What goes: travel_v54 loader ATTACK_LAND const, PLAY_FLAGS entry and attack_land_on(); attack_jump_v53.landing_reg_s() now returns t_reg (the OFF path); TravelV54/WeaponsV54 consts there; travel_v54.json flag in flags/_flag_doc/v53 + v55_flip block; test_sw2d_fold env entry + check line; test_old_model key; swreg entry; test_landfull comment.
- Loader default check: PLAY_FLAGS const already forced false over data, so the play value was OFF whatever the data said; removal = today's behaviour exactly.
- Checks: parse check of changed scripts bad=0. test_landfull / test_attackjump / test_sw2d_fold error identically on base in the cloud (space layer: "Invalid access to property 'sim'"), so cloud cannot judge them: PC row owed when it lands.
- Left as history: tools/v54_switch_walk.sh and v55_switch_walk.sh still name REACH_ATTACK_LAND_V54 (now a no-op env).
- No PLAY_SAFE line needed.
