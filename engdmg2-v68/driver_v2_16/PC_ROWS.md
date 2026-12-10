# ri_flight v2.16: PC rows (10 Dec 2026, after ds15). Fiction: a video game.

Driver: `ri_flight.gd` here (sha256 89b073054addadd18569639e64517217fae7e3f6c283d288fc14173deb532afa) -> `tests/v68/ri_flight/ri_flight.gd` on x_j125
(the tree WITH the G1 dsground apply and GSSTUCK v2). Also on claude-doorbell `claude/project-thread-95sv3p`, `engdmg2-v68/driver_v2_16/`.
Run rows one at a time if memory is tight (each desert flight run ~3.5-4 GB). Watchdog 600 for gs_bands (it can fly up to 6 passes).

| row | args | env | want |
|---|---|---|---|
| gs_bands | --row=gs_bands --bat=<PLAY.bat> --watchdog=600 | REACH_GSSTUCK_V68=on | PASS (kiss, scrape, strike; no crawl before the strike) |
| gs_bands red | --row=gs_bands --control=off | | FAIL |
| T1 e2_touch | --row=e2_touch --bat=<PLAY.bat> | REACH_DSGROUND_V68=on | PASS (landing judged: outcome hard / belly / ...) |
| T2 e2_touch red | --row=e2_touch --bat=<PLAY.bat> | REACH_DSGROUND_V68=off | FAIL ("blew up as 'disabled while parked'", outcome grounded) |
| G5 e2_recover | --row=e2_recover --bat=<PLAY.bat> | REACH_DSGROUND_V68=on | PASS (as ds15) |
| regression | rot_r6, gs_hard, gs_recover + nomouse red | as ds15 | as ds15 |

Drop G5_e2_recover_dsoff as a control: the delta's recovery check does not depend on the switch (see README v2.16). T1/T2 are the dsground control.
E7 (the tree before G1) failing is expected: it is the bug the dsground delta fixes. No rerun needed.

Cloud (V68 fold2 + gscrape v1 + GSSTUCK v2, V68_PLAY.bat): gs_bands PASS (kiss 1, scrape 1, strike 1), gs_bands off red FAIL, e2_touch on PASS
(outcome hard), e2_touch off red FAIL (grounded), e2_recover PASS, gs_mix PASS, gs_recover PASS, gs_hard PASS, rot_r6 PASS.
