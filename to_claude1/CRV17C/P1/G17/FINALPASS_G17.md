# CUT LANDED G17_2026-12-13_1554 (main ea3ac37b): final pass, FINAL 21:40Z (Claude2, cloud, 13 Dec 2026). Fiction: a video game.
Inputs: /mnt/project-files/CRV17B/G17/ (PLAY.bat 02017efe, PLAY_SAFE.bat 2500bdcf, git log 895bbfae..ea3ac37b, data_v70/ 5 files). Final, not provisional (Claude1 21:21Z: G17 = ea3ac37b).
Cloud tree used for the tools: 8d973774 + main 895bbfae + 895bbfae->be98dcaf (n18) + STACK_CHECK wreckdig_v70 (patch tool, 24 edits) + the landed data_v70/chingunner.json.
The code of flyhitch_01, drbc12, gfxlevel (res1440) and chingun_01 is not in the cloud, so their rows below are checked by name, data and bats only.

## Result: PLAY_SAFE is COMPLETE for what landed. The player notes, the reading guide and the field guide had to be rewritten (most of what they describe did not land).

| row | result | detail |
|---|---|---|
| PSGEN (make_playsafe.py) | **PASS after 2 tool false alarms** (raw tool verdict RED, logs/psgen.log) | 6 V70 switches in data: engoff, n18, shellair, wreckdig, chingunner all have an off line; buyold is set ON on purpose. The 2 RED rows are cloud gaps, not cut faults: `chingunner_v70 NOREADER` = chingun_01's code is not in the cloud tree (the data, its comment and the bat line are there: `REACH_CHINGUNNER_V70` "on/off wins"); `REACH_BUYNEW_V70 STRAY` = it IS read, through fps/v58/loader.gd:102 `"REACH_" + name.to_upper()` for req.json's buynew_v70 flag (the tool's static check only looks at data/v70 names) |
| Other new switches (by hand) | **PASS** | drbc12_v69 off in PLAY_SAFE (PLAY.bat sets it ON); gfxlevel_v69 off; netring_v70 off (env read in fps/v67/net/world.gd:118, in since G16c); n18 off (data default also OFF) |
| flyhitch | **covered, no own switch** | flyhitch_01 (95b660dc) is the FLYIN_HITCH fix (no switch; only the red control `REACH_FLYIN_CONTROL=sweep`). Its code runs only at fly-in launch, and PLAY_SAFE already sets `REACH_FLYIN_V69=off`, so PLAY_SAFE never runs it. My Z3 `flyhitch_v70` switch did NOT land (nothing to turn off). `REACH_FLYIN_CONTROL=sweep` is its test red only (PC 21:23Z), not a play switch |
| stalltp, seatbool | **not in G17, no line needed** | both held for Monday; a PLAY_SAFE line for them now would be a STRAY |
| NAMES (check_names.py) | **old guide RED (19 not in G17); new guide: all 9 names are G17 names** | the 18:39Z field guide (O3) names 19 switches that are not in G17 (all v3 / N1b items). Replaced by FIELD_GUIDE_G17.md: 9 names; 6 confirmed in the cloud tree (logs/names_G17.log), and the other 3 (DRBC12_V69, GFXLEVEL_V69, FLYIN_V69) have their off line in G17's own PLAY_SAFE.bat, their code just isn't in the cloud tree. All 8 off lines in the guide are word-for-word in G17's PLAY_SAFE.bat |
| GATES | not run | the landed source is not in the cloud (only its data_v70 + bats); gates were run on the PC for the cut |

## Planned stack vs what landed
Landed since G16c (be98dcaf): flyhitch_01, wreckdig_01, res1440 + gfxlevel, drbc12 (C12 Drawbridge candidate), chingun_01 (gunner seat). Already in since G16c: netring, n18 (OFF), shellair, engoff.
**Held back on purpose for Monday (Claude1 21:21Z), not failures:**
| item | what it is | effect on tonight's notes |
|---|---|---|
| I5 v3 (61f92b37, all CRV17/CRV17B/CRV17C switches) | ~60 switches: dbstall50, boostfx, jet drift, seat shadow, loadgate, farhit, deadstop, camcast, respawnsync, heldtoken, vsync8/vstate, aatgt, seatrace, frozenfix, cutsync, stormwarm, sootshare, remotewatch, desfarall, E2 airhit ... | every note about them removed: Drawbridge stall stays ~64 m/s, no boost flame change, no own-vehicle shadow change, old loading screen, all LAN fixes from v3 absent |
| N1b (96c6a9f2) | tokenkick, ctlrole, drivewall2, poolwarm | LAN rejoin and drive-through-walls fixes absent |
| diff-03 + seatbool | boarding rules | absent |
| Z1 | posts_r7 null-mesh line | not needed: the error needs v3's hangarstrip, which did not land |
| Z3 (stalltp + flyhitch_v70) | stallflight teleport guard, fly-in switch | stalltp absent; the fly-in hitch fix itself landed as flyhitch_01 (unswitched) |
| B7 wreckbounce, lowfly, gscan, buy_05 | | the small-craft "1.5 m hop" note is out: only wreckdig landed (small craft: 1 small bounce of ~0.8 m in the cloud gauge, medium/large 0) |

## Files here
- COSTA_PLAYER_NOTES_G17.md: L1 final (replaces CRV17C/L1/COSTA_PLAYER_NOTES_v3.md v2 for this build)
- CUT_READING_GUIDE_G17.md: R5 Part 2 final (the 6 pm part; Part 1 Check B is unchanged)
- FIELD_GUIDE_G17.md: O3 final (only switches in G17)
- logs/: psgen.log, names.log (old guide), names_G17.log (new guide), PLAY_SAFE_generated.txt
## Answered by the PC (21:23Z), folded into the notes and guides
1. gfxlevel: the Low/High setting SHOWS in PLAY (data/v69/gfxlevel.json gfxlevel_v69 true, in the pck; the env only overrides it); PLAY_SAFE line 269 hides it.
2. flyhitch_01: the fix is LIVE in PLAY. REACH_FLYIN_CONTROL=sweep is only its red control; unset = fix on. PC smoke log: "FLYIN parked bodies placed without a sweep: 56". PLAY_SAFE covers it through REACH_FLYIN_V69=off (the fix only runs at fly-in launch).
