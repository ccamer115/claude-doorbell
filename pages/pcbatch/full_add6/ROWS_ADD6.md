# ROWS ADD6 (bat\, PC tree 2). Fiction: a video game.
| row | what | expect |
|---|---|---|
| 00o_preflight_add6 | tree check | 2 SAME (probe f16ddd29, vulture_v68.json cb514fd8); again at the end of 99o |
| 31e_e2e_bare_on_holdlog | 31d + holdlog=on | PASS as 31d; E2HOLD 0 game-hold stretches; E2HOLD LOCKS 0 (cloud: PASS, 1120 walks) |
| 32e_e2e_bare_red_off_holdlog | RED (geometry): 32d (switch off) + holdlog=on | FAIL; every LOCKED walk tagged "game hold: none" (cloud: 38 LOCKED, 0 during a game hold) |
| 41r_e2e_desert_red_hold | RED (hold): live desert, --redhold | FAIL; "the monitor names the hold: yes"; before 0, during the camera 6-8, after 0 of 8 dead (cloud lab: 0 / 8 / 0) |
| 34e_e2e_desert_on_holdlog | 34d + the monitor | as 34d (FAIL if the deaths recur); read E2HOLD DEATH (last damage), the tags on LOCKED lines, E2HOLD LOCKS |
| 34u_e2e_desert_on_nodeathcam | 34e with REACH_DEATHCAM_V66=off (survival on) | the cause A/B: no LOCKED walk during a game hold if the death camera is the hold |
| 34p_e2e_desert_noe2caps | Claude1's proof row: 34e with the E2 caps file aside | FAIL (WALK 71, the switch-off locks tagged none); a lock tagged deathcam = not the caps (cloud lab: 7 none + 1 deathcam) |
| 99o_run_add6 | all of the above in that order | |
Timeouts: bare 900 s, 41r 1200 s, desert 2400 s (34d took 1332 s).
