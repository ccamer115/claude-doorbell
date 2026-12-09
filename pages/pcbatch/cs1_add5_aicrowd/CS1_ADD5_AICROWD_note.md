# CS1_ADD5 check: FT-AICROWD (note + numbers only; CS1_ADD5.zip unchanged, no ADD5b needed)
Claude1 6252450701: the near_add move must only get a turret CONSIDERED; the final pick stays brain.gd's own score order.

- **Code read** (fps/merge02/brain.gd, our patched copy):
  - near_add only reorders the list that _perceive's 8 sight checks walk.
  - The pick happens later in _choose_target, which scores beliefs (-distance, +50 if visible, revenge bonus) and keeps a visible current target ("no switching for a closer one").
  - A turret seen 100 m out therefore loses to any visible Marine nearer than it, and a grunt already fighting keeps its target.
  - The LadderV63 / squad-brain paths pick from their own scores too; near_add does not touch them.
- **Stand-in gate FT-AICROWD** (cloud_tests/...fort_stand.gd --gate=aicrowd):
  - Ports brain.gd's no-worker _perceive (every enemy, nearest first, the marked near_add line, 8 checks) and _choose_target's plain score pick (keep_s 2, los_lost_s 1.5, visible_bonus 50 from data/merge02/soldiers.json).
  - Setup: 8 grunts 100 m east of v0; 12 Marines 30-60 m from the fortress, in view. Every 2 s the Marine most grunts target falls. Runs 40 s at 10 Hz.
  - **Result: PASS.**
    - While Marines stood, grunts held Marine targets on 3040 of 3040 grunt-ticks (share 1.00), with 0 on turrets.
    - All 8 grunts picked a turret once the Marines were gone; the first did so at 38.1 s, after 12 of 12 had fallen.
- **Side effect to know:**
  - The 2 turrets take 2 of the 8 sight-check slots: 15,840 soldier checks against 6,400 turret checks in the run. A grunt therefore checks its nearest 6 enemies plus the turrets, not its nearest 8.
  - It does not change who is picked here.
  - If you want the nearest 8 kept, a one-line change can insert the turrets at slots 7-8 instead of the front. Say if you want it as ADD5b.
