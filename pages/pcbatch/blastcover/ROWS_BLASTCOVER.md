# ROWS: BLASTCOVER_V68 (Claude2, 9 Dec 2026)
Fiction: a video game. Logs land in BLASTCOVER_V68\logs (batch_summary.txt). Grep ^BLASTCOVER68.
| row | what | expect (cloud) |
|---|---|---|
| bc00 | preflight + hook check | 5 SAME after APPLY step 1; needed missing 0; HOOKS 0/4 before bc01 |
| bc01 | apply the 4 hook lines | HOOKS 4/4 present |
| bc51 | GATE bare E2, switch on | PASS: HOOKS 4/4, CLOSED HULL blocked 5/5, OPENINGS + NEAR MISS hurt as before 7/7 |
| bc52 | RED switch off | FAIL: CLOSED 0/5, openings 7/7 |
| bc53 | RED walk-in shell counted as hull | FAIL: openings 3/7 (inline_near, inline_far, doorway_ground, doorway_inside blocked) |
| bc54 | GATE bare, stand-in turned 45 deg | PASS 5/5, 7/7 |
| bc57 | PUT-BACK: hooks out (bytes MATCH), probe on, compare with bc52, hooks back | FAIL HOOKS 0/4, CLOSED 0/5; COMPARE SAME; HOOKS 4/4 at the end |
| bc55 | GATE desert, real Vulture (E2 bound), real game | PASS 5/5, 7/7 (not run in the cloud); ARM lines show the craft's own hit points lost per blast |
| bc56 | RED desert, switch off | FAIL, CLOSED 0/5 |
Each ARM line: per path, the damage now and "before" (the same blast with the switch off), "asked" when the hook asked blastcover.
The INFO doorway_wall line is not in the verdict: in the doorway, with the blast behind the ramp's side wall, the blast is blocked (see NOTES).
