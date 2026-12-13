# GOLDEN_G17 diff 2: Drawbridge position (Claude2 CRV17B-12 thread, cloud, 13 Dec ~22:00Z). Fiction: a video game.
Tree /tmp/w/g17 = 8d973774 + main 895bbfae + I5 v3 + MAIN_be98dcaf diff + N1b (commit 9ea7bd08, no Z1, no flyhitch); placeholder glbs + stub flat r16; tests/golden/g_boot_world.gd headless --fixed-fps 60.

| arm | aircraft[0][1] = vehicles[1][1] (pelican, mm) | Node3D | nodes_total |
|---|---|---|---|
| v3 + N1b as in data (arms/bw_v3N1b_on_c2b.json) | (-5462518, 6875299, 5457518) = the PC "actual", exact | 382 | 25312 |
| same + REACH_DBSTALL50_V70=off (arms/bw_v3N1b_dbstall50_off.json) | (-5463091, 6872810, 5458091) = the golden "expected", exact | 382 | 25312 |

Full JSON compare of the two arms: only these 6 fields differ.

## Row
| row | cause | line | verdict |
|---|---|---|---|
| aircraft[0][1] / vehicles[1][1] Drawbridge moves 0.57 / 2.49 / -0.57 m | dbstall50_v70 (v3, CRV17C B5) | fps/v69/stallflight/stallflight.gd:264-266: `db50 = dbstall50.mps(_cid)`; `own = db50` -> vref and drag_g rescaled for a 50 m/s stall. The boot Drawbridge is flying under STALLFLIGHT for the 180 boot frames, so the new stall speed changes where it is at dump time. | **INTENDED** (Costa 17:34Z "50 meters per second stall"). Re-record the golden. |

N1b moves nothing in boot_world: the switch-off arm is the base row exactly, with N1b on. Not a regression.
