# ROWS ADD7 (bat\, PC tree 2). Fiction: a video game.
| row | what | expect |
|---|---|---|
| 00p_preflight_add7 | tree check | 2 SAME (probe f0aa095f, vulture_v68.json cb514fd8); again at the end of 99p |
| 31f_e2f_bare_on | 31e with the ADD7 probe | PASS as 31e; DEATHGATE: on; 0 walks paused (cloud: PASS, same walk lines as ADD6) |
| 43k_e2f_desert_red_redcount | RED: 34e + killat=309,324,339 + --redcount (keeps counting through the death camera, as ADD6) | FAIL; LOCKED on walks 309 (SWEEP), 324 and 339 (JAMB34C); DEATHGATE "(red --redcount) ... counted through" lines (cloud lab: exactly those 3) |
| 42k_e2f_desert_killat | the gate with the same three forced deaths | PASS; DEATHGATE walk 309 / 324 / 339 "paused ... walked again after the respawn"; 0 VOID (cloud lab: PASS, 3 paused) |
| 34f_e2f_desert_on | 34e with the ADD7 probe (live survival, death camera on) | PASS if the death camera was the only cause (GUESS); each death names its walk; 0 VOID |
| 34fb_e2f_desert_on_blastcover | OPTIONAL: 34f + REACH_BLASTCOVER_V68=on + REACH_BLASTCOVER_LOG=1 (after bc00/bc01 GOOD; REACH_BLASTCOVER_CONTROL unset) | PASS; BLASTCOVER lines say which blasts were BLOCKED |
| 99p_run_add7 | all of the above in that order (34fb only with WITH_BLASTCOVER=1) | |
Timeouts: bare 900 s, desert 2400 s (34e took ~1330 s; each pause adds the rest of the 7 s camera + 0.5 s).
Read: "E2EDGE68 DEATHGATE: ..." (summary: paused, VOID, counted through, forced deaths, wait), one line per paused walk, E2HOLD DEATH (last damage).
A walk the gate marks 4 times in a row is VOID: the verdict says VOID (never PASS) and exits 1.
