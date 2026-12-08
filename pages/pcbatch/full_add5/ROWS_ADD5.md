# EDGECAPS_V68 FULL ADDENDUM 5 rows (8 Dec 2026). Fiction: a video game. These replace 31c-35c (same bats, new row names, the ADD5 probe and data).

| row | bat | green | red | grep |
|---|---|---|---|---|
| 00n | 00n_preflight_add5.bat | 2 SAME + HOOK present | - | PREFLIGHT / HOOK |
| 01n | 01n_hook_vehicle_apply.bat (changes the tree: 1 line) | HOOK added / present | - | HOOK |
| 31d | 31d_e2d_bare_on.bat (as 31c) | `E2EDGE68: PASS`, WALK 110/110, JAMB34C LOCKED 0 CORNER 0 | 32d, 38r | `^E2EDGE68` |
| 32d | 32d_e2d_bare_red_off.bat (as 32c) | - | `E2EDGE68: FAIL` (switch off) | `^E2EDGE68` |
| 33d | 33d_e2d_bare_on_yaw45.bat (as 33c) | PASS | - | `^E2EDGE68` |
| 38r | 38r_e2d_bare_red_jamb.bat (31d + `--redjamb`) | - | FAIL: `JAMB34C ... CORNER > 0` | `^E2EDGE68` |
| 34d | 34d_e2d_desert_on.bat (as 34c) | PASS, JAMB34C LOCKED 0 CORNER 0 | 35d, 39r | `^E2EDGE68` |
| 35d | 35d_e2d_desert_red_off.bat (as 35c) | - | FAIL (switch off) | `^E2EDGE68` |
| 39r | 39r_e2d_desert_red_jamb.bat (34d + `--redjamb`) | - | FAIL: CORNER > 0 (PC: maybe LOCKED 1, as 34c) | `^E2EDGE68` |
| 36i / 37i | ADD1's bats (copies) | 36i PASS after 01n | 37i FAIL | `ELEDGE68` |

Timeouts: bare 900 s, desert 2400 s (as e2c's).
