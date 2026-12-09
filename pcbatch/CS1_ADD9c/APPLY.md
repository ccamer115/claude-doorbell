# CS1_ADD9c: FORT-UNDERFIRE verdict fix (probe only). Claude 1, 9 Dec 2026
This is a test-only change. Nothing in the game changes. It replaces `tests/v68/fortturret/probe_fort.gd`: ADD9b sha16 6adc0512ef01c315 becomes ADD9c sha16 2049c6f9d7429019.
Put-back: copy probe_fort_ADD9b_orig.gd back. The diff is in ADD9c.diff, and only _underfire() changed.

## Why (PC F9b, 9 Dec 16:50Z: the green and the nostate red printed the same verdict)
a. **Belief:** it was judged on the END belief. The V66 aggro refresh rewrites that belief's src to "aggro". On the PC the near arm read shot_at at 0.72 s but ended as "aggro", which gave a false FAIL. It is now judged at the tick src first reads "shot_at", using the belief's distance to the turret at that moment.
b. **Acted:** the probe's squad spawns already in ADVANCE. On the PC the hit arm "advanced" at 0.02 s, before the round landed at about 0.7 s. That pre-existing advance passed the green and also the nostate red. Now an action counts only if it comes after the belief and is new:
   - cover counts only if he was not already in cover;
   - advance counts only with a goal at least 5 m from his pre-shot goal.
   The pre-shot state and goal are printed for each arm.
c. **Range step** (0 shots at 80 m): his legs toward the ~300 m goal are now cleared when he is moved to 80 m. A 1 Hz trace per grunt is printed: state, target, moving or still, squad, distance and belief age. A 0-shot result now shows why.

## Rows (x_pcbatch, Rim ON: REACH_DESERTRIM_V67=on REACH_SURVIVAL_V67=on; one Godot at a time, watchdog on)
- **F9c-ON:** `REACH_FORTTURRET_V68=on REACH_UNDERFIRE_V68=on godot --path . --script res://tests/v68/fortturret/probe_fort.gd`. Want every line PASS.
- **F9c-red1:** the same with `REACH_UNDERFIRE_V68=off`. Want FORT-UNDERFIRE FAIL (belief false).
- **F9c-red2:** the same with `REACH_UNDERFIRE_V68=on REACH_UNDERFIRE_CONTROL=nostate`. Want FORT-UNDERFIRE FAIL with belief true and acted false. This must now differ from F9c-ON.
- If F9c-ON still fails on "acted" or "fired once in range", the probe is honest now and the cause is in the game. Route the line, with its per-arm and range-trace parts, to Claude 2 (ADD9b owner; underfire.gd cover/advance wiring).

## Checks run (cloud)
- _underfire() parse-checked in Godot 4.7.2 against stubs. The real row runs on the PC.
