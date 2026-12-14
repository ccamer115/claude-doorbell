# REVIEW_STACK v4 gates: e7219965 + v3 + v4 (cloud rig). Fiction: a video game.
Diffs and shas: see STACK_ORDER_v4.md and SHA256.txt. Bat: PLAY_SAFE_e7219965_full.bat.

| gate | result |
|---|---|
| swreg | GREEN |
| playsafe | GREEN, 214 switches, 0 missing |
| dupkeys | GREEN |
| exledger | GREEN, 509 |
| batenv join | GREEN |
| batenv readers (C7) | GREEN, 0 dead lines |
| rmflag | PASS |
| growscan | GREEN (squadreturn table now bounded; 3 rows baselined with reasons) |
| u5scan | GREEN |
| deadcode | PASS |
| sound | PASS 66/3/0 |
| hdr | GREEN, 0/186 stale |
| swdoc | GREEN |
| testskip | PASS, 2307 files |
| gaugecov (A4) | PASS 200/200 |
| comdrift (Y8) | PASS |
| import | 0 script errors |
| covmap | GREEN, 220 switches, 0 red |
| warnscan | GREEN, 0 new (after int fixes in netfuzz soak) |

## Golden: e7219965 vs e7219965 + v3 + v4, same rig
6/6 SAME (boot_world, damage_table, flight_tape, hit_table, soldier_trace, wave_schedule). This includes the MON_1 brain/wave/motion split.

## v4 switch gauges (ON / red)
- tokenname: PASS / TK-4 FAIL.
- recutc: PASS / FAIL bad=2.
- beetlelines: GREEN.
- lenfuzz: GAUGE GREEN (red fails).
- survadmit ON: PASS. Its red is the --control=off arm; it was not rerun here (owner: FAIL).
- riderlos (stand-in-glb rig, ph_glb.py): PASS 0 fail. Reds off/noblock/nopass: FAIL 3/2/1.
- squadreturn (stand-in-glb rig): PASS 3/3. Red: R2/R3 FAIL.
- squadwatch / squadreturn, owner rig on e7219965+v3+v4: SQW PASS / red FAIL (falls 1000 m); SQR 3/3 / red R2 FAIL (5 km). My rig fails were gauge spawn heights (fixed in v4: tests-only 48de325a, Marines and player hops at terrain height).
- headclaim, drawnbody: owner runs (B10 8/8 + red; B1 RV-GHOST red).
