# ri_flight v2.15: PC rows (10 Dec 2026). Fiction: a video game.

Driver: `ri_flight.gd` here (sha256 1bfa230eff90cda27f892deffeb6b6af5fe48f1c5d0519113d638c67258cbe1c) -> `tests/v68/ri_flight/ri_flight.gd` in the PC test tree.
Also on claude-doorbell branch `claude/project-thread-95sv3p`, folder `engdmg2-v68/driver_v2_15/`.
Same tree, packages and bat as ds14 (driver v2.14 + GSSTUCK v2 + dsground, x_j125). Only the driver file changes.

## What was wrong (ds14 "no candidate Drawbridge ... left the ground")
The play bat has REACH_DROPIN_V67 / REACH_BASEDROP_V67 on. The drop-in cutscene sets `awaiting_release` on every tick for ~26-29 s of game time,
so every key the driver held was zeroed, and all six lift tries landed inside it. The cloud passed by luck (its last try came 0.1 s after the
cutscene ended). v2.15 waits for the drop-in to finish (`drop-in gate: waited N s` line), then lifts on the first try.
A per-frame key guard also undoes foreign pauses and presses held keys again after any cancel_inputs (`KEYGUARD:` lines, counts in the final line).
The same fix unblocks stallflight R4-R7 and the rolltakeoff rows that use ri_flight's lift-off.

## Rows (same args as ds14; watchdog 420)
| row | args | env | want |
|---|---|---|---|
| rot_r6 | --row=rot_r6 --bat=<PLAY.bat> | | PASS |
| gs_bands | --row=gs_bands --bat=<PLAY.bat> | REACH_GSSTUCK_V68=on | PASS (kiss and scrape, no crawl before the strike) = S5 |
| gs_hard | --row=gs_hard --bat=<PLAY.bat> | REACH_GSSTUCK_V68=on | PASS |
| gs_mix | --row=gs_mix --bat=<PLAY.bat> | REACH_GSSTUCK_V68=on | PASS |
| gs_mix x4 | --row=gs_mix --mix=flyfeel_v65 / jetstall_v66 / zkeep2_v67 / flightdmg_v67 | REACH_GSSTUCK_V68=on | PASS |
| gs_recover | --row=gs_recover | REACH_GSSTUCK_V68=on | PASS |
| gs_recover_red | --row=gs_recover --control=nomouse | REACH_GSSTUCK_V68=on | FAIL |
| E7 e2_recover | --row=e2_recover --bat=<PLAY.bat> | | PASS in the cloud (see note) |
| E7 red | --row=e2_recover --control=norecover | | FAIL |
| G5 x3 | --row=e2_recover --bat=<PLAY.bat> | REACH_DSGROUND_V68=on | PASS (repair gives the stick back) |

Check in each log: `GSSTUCK applied: controller holds_slide line True, gscrape.gd func holds_slide True, REACH_GSSTUCK_V68=on` (proves GSSTUCK is in),
`DSGROUND applied: ...`, `drop-in gate: waited ...`, `off the ground on try 0`, and the final `keyguard=edges N/...` (expect edges 0 or a few).

## Cloud results (Godot 4.7.2 headless, V68 fold2 + gscrape v1 + GSSTUCK v2, V68_PLAY.bat)
- PASS: e2_recover (dsground on), rot_r6, gs_hard, gs_mix (all five flags), gs_mix flyfeel / jetstall / zkeep2 / flightdmg, gs_recover. All lifted on try 0, keyguard edges 0.
- Reds FAIL as wanted: gs_recover nomouse, e2 norecover.
- Guard proof: under `--chaos` (cancel_inputs every 0.7 s, a pause every 4 s), e2_recover and gs_mix PASS; `--chaos --no-guard` sticks at boarding until the watchdog, as the PC did.
- gs_bands FAILS in the cloud now: the first pass at -1.6 deg runs off the far end of the strip (2.2 m above it) and the re-flown pass meets something off the strip and crawls.
  This is the route from where the drop-in leaves the craft, not lift-off. The PC passed gs_bands in ds14. v2.15 flies a pass again when it leaves the strip without touching.
- E7 note: in the cloud, e2_recover recovers with dsground OFF as well as ON, and the `--control=oldground` red passes too, so the driver can't tell those apart here.
  The PC E7 failure ("disabled after 7 s, AGL 290 m, ds_grounded true") may not repeat with v2.15. If it does, the e2 lines now print `repair_allowed` and the last 8 engine events, so the cause will show.
