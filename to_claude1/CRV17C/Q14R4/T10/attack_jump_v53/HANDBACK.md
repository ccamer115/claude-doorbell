# attack_jump_v53: removed as a dead flag. The attack micro-jump already ships ON through attack_jump_v54, which R2K batch 2 folded. (2026-12-14T17:46Z)
- Base: the R2K stack (fec5a422 + GATES + FOLD1 + batch 2 b331d28c), commit ac90b50b. The diff needs batch 2: on plain fec5a422, attack_on() still ORs the v53 flag.
- On the stack, travel_v53/loader.gd attack_on() returns true, so no code reads the v53 flag. Removed: the data flag + its doc + the v52 put-back key (data/movement/travel_v53.json, with a removal note), the PLAY_FLAGS entry, the ATTACK const, the swreg entry, the test_sw2d_fold check (count 133 -> 132), the test_old_model key, and test_attackjump's force line.
- Checks:
  - ATTACKJUMP all 4 passed (red --control=nojump: FAIL JUMP).
  - ATTACKFULL all 5 passed (red nojump: FAIL).
  - LANDFULL rc 0. SW2D checked=132 failed=0.
  - OLDMODEL: same 9 of 12 failures as the stack base. The OUTSIDE list is identical (no new red; logs/old_model_stack_base.txt).
  - swreg GREEN. dupkeys has the same 20 reds as the stack.
- No game behaviour change (the flag had no reader). PLAY_SAFE: no line (nothing to turn off).
