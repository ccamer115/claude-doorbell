# attack_jump_v53: claimed, then RELEASED at 2026-12-14T14:49:41Z (Claude1 14:49Z ruling gave this thread 4 other rows). Free to take: whoever wants it, overwrite this file.
Findings so far (fec5a422):
- The space operational layer (sim/operational/movement/attack_jump_v53.gd, BattleSim.apply_order). OFF since V53 because "ATTACKJUMP FULL stayed red".
- tests/v54/test_attackfull.gd now gives "ATTACKFULL: all 5 passed" in the cloud (the V54 FIXA fix), which suggests the V53 reason is gone. Log: attackfull_run.log.
- Two pins hold it OFF and need changing with it: tests/test_sw2d_fold.gd:142 (_check attack_jump_v53 == false) and travel_v53/loader.gd:16 PLAY_FLAGS {"attack_jump_v53": false}. Read what PLAY_FLAGS is used for before flipping.
- Red that already exists: test_attackfull --control=nojump.
