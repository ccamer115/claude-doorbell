# stallflight_v69 v1.4f: PC rows (10 Dec 2026). Fiction: a video game.

Package: claude-doorbell `claude/project-thread-4i8amc`, `stallflight-v69/stallflight_v69_v1/` (also /mnt/project-files/stallflight-v69/).
Apply: copy `files/` over the tree, then `python -I tools/patch_stallflight_v69.py <source_dir>` (`--check` first; `--revert` undoes).
Driver for the in-game rows: `ri_flight.gd` v2.16 (doorbell `claude/project-thread-95sv3p` a07f510, `engdmg2-v68/driver_v2_16/`) at
`tests/v68/ri_flight/ri_flight.gd`. If rolltakeoff_v69 is in the tree, rerun its patcher after copying `files/` (it owns the 1.6 g rows).
The in-game rows set REACH_FREEFALL_V68=on themselves (stall flight hands over to the V68 free fall), turn toward a map corner in HOVER
before the entry, and fail with a log line `sf EDGE` if a flight leaves the map. Watchdog on every row; one in-game row at a time if memory is tight (each about 3.5 to 4 GB).

## R4 to R7: in-game rows (`--script res://tests/v69stallflight/ri_stallflight.gd -- ...`)
| row | args | want | time |
|---|---|---|---|
| R4/R7 sf_fly | --row=sf_fly --bat=<PLAY.bat> | PASS | about 16 min (climbs to 4,800 m) |
| R4 red | --row=sf_fly --bat=<PLAY.bat> --control=off | FAIL | 16 min |
| R7 red | --row=sf_fly --bat=<PLAY.bat> --control=noswing | FAIL | 16 min |
| R5 sf_engine | --row=sf_engine --bat=<PLAY.bat> | PASS | 9 min |
| R5 red | --row=sf_engine --bat=<PLAY.bat> --control=nohit | FAIL | 9 min |
| R6 sf_handover | --row=sf_handover --bat=<PLAY.bat> | PASS (change over 3 ticks about 0.2 m/s; cloud) | 9 min |
| R6 note | --row=sf_handover --bat=<PLAY.bat> --oldfall | FAIL or marginal: the old glide script's jump (not a gate, a record) | 9 min |

## R8: gauge arms per craft (`--fixed-fps 60 --script res://tests/v69stallflight/stallflight.gd -- ...`), under 1 min each
For each of `--craft=sabre`, `--craft=bombard`: `--arm=` unit, off, handsoff, dive, climb, nostop, topspeed, boost: all PASS (boost is
judged by BOOST-FIXEDWING-NONE on these). `--craft=trebuchet`: SKIP on the flying arms (no fast-flight mode).
Height fade: `--arm=climb --craft=sabre --h=300 --set=thrust_static_g=1.6` PASS; with `--set=alt_fade_from_m=0` added FAIL. Same for bombard.
Drawbridge (no --craft): the 12 arms unit, off, handsoff, dive, climb, nostop, topspeed, nohelp, transition, boost, entry, flyseq PASS;
reds `boost --control=autoboost`, `boost --set=boost_to_stall_frac=0`, `boost --control=fixedkick` FAIL.

Extra thrust input: `--arm=extra` PASS; `--arm=extra --set=extra_g_max=0` FAIL.
Own stall speed (only on a tree with MOTH_V68d): `--arm=unit` PASS; with env REACH_JETSTALL_CRAFTSTALL_V68=on and
`--set=use_jetstall_craftstall=0` FAIL.

## R9: frame time (PC only, quiet PC, control arm in the same hold)
Desert profrow / des_skirmish with `REACH_STALLFLIGHT_V69=on` against `off`, player flying the Drawbridge in FLIGHT. Want: no measurable
difference (the hook is one call per piloted craft per tick).

## R10: core gate with the switch OFF
The build's usual core gate with the package applied and `REACH_STALLFLIGHT_V69=off`. Want: same as before the apply.

## v1.4g rows (10 Dec): the per-craft skip
Headless, `--fixed-fps 60`, script `res://tests/v69stallflight/stallflight.gd`, no play-build env:
- S1 `-- --arm=skip` want PASS; S2 `-- --arm=skip --craft=sabre` want PASS; S3 `-- --arm=skip --craft=bombard` want PASS
- S4 red `-- --arm=skip --control=noskip` want FAIL (SKIP-DATA, SKIP-OLDMODEL)
- S5 Moth in the game on the PC tree (has MOTH_V68e): mo01 with REACH_STALLFLIGHT_V69=on REACH_FREEFALL_V68=on REACH_HOVERTRIM_V68=on.
  Want with the skip: the same bars as stall flight OFF (zspeed "climbing at the end" passes again). Red: REACH_STALLFLIGHT_CONTROL=noskip
  gives the v1.4f result (that one bar fails).
- Rerun R8's logic arms once (any arm, all craft) to see nothing else moved.

## v1.4h rows (10 Dec): the old stall rule's nose push
Headless, `--fixed-fps 60`, script `res://tests/v69stallflight/stallflight.gd`, env REACH_JETSTALL_V66=on:
- H1 `-- --arm=nostop --craft=sabre` want PASS; H2 `-- --arm=nostop --craft=bombard` want PASS; H3 `-- --arm=climb --craft=sabre` want PASS
- H4 red `-- --arm=nostop --craft=sabre --control=oldnose` want FAIL (NOSTOP-MOVING, NOSTOP-STALL)
- H5 the whole logic list once with the play build's env and once without (cloud: 55/55 both ways).
- For Costa's flight: slow a Sabre with the throttle shut. The nose must stay where he holds it until about 92 m/s, then drop.
