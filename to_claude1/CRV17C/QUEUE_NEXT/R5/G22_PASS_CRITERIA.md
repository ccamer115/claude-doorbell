# G22 PC pass criteria, one table per row (R5, refill 28). Claude2 cloud, 15 Dec ~08:35Z. Fiction: a video game.
Tree: PC main 40c89b29 + REVIEW_STACK v7d (76c7ad88), bat PLAY_SAFE_40c89b29_v7d.bat (f4727b09). Jolt is the G22 default (Godot Physics = fallback).
How to read: run the row, compare with **Expected**. Inside **Tolerance** = PASS. Outside = read **A fail means**, then set the **Flip OFF first** line (one `set "...=off"` line from the v7d bat) and rerun only that row. If the rerun passes, ship G22 with that line in PLAY_SAFE and send the log; if it still fails, the cause is elsewhere: send the log, ship nothing new.
Numbers marked GUESS are not measured on a PC; every other expected value comes from a gauge's own rule or a cloud run.
Bars used everywhere: frame p95 <= 16.7 ms (60 fps), draw calls <= 1,000 (whole scene), 0 SCRIPT ERROR lines after the row's start mark.

---
## Row 0. DLL set (K4 step 0)
| | |
|---|---|
| Run | `python -I tools\v70\nativestamp\native_stamp.py check .` (K4 PC_RUN_V7C.bat step 0, fixed in P4 so SUMMARY shows the real exit code) |
| Expected | `NATIVESTAMP RESULT GREEN`, one GREEN line per library (reach_ai, reach_sight, reach_soldier) |
| Tolerance | none |
| A fail means | a DLL in bin/ is not a recorded build of today's source (G19 case), or the stamp only knows the linux .so (Jolt findings item 2: the stamp must be platform-aware; until that lands a RED naming only *.so is the known gap, not a bad DLL) |
| Flip OFF first | nothing to flip: rebuild/restamp the DLLs (`native_stamp.py stamp . <lib> --add --builder pc <dll>`). Every native row below is void until GREEN |

## Row 1. bgnodraw (loadfinish effect draws)
| | |
|---|---|
| Run | K4 rows\PC_ROW_BGNODRAW.bat |
| Expected | `BGNODRAW PASS` (ND1-3); `-- off` arm FAIL ND1 ND2; `LOADFINISH RESULT PASS` |
| Tolerance | none (read the lines; the bat exits 0) |
| A fail means | effects still draw behind the load screen after the lift (wasted draws in the first seconds) |
| Flip OFF first | `REACH_BGNODRAW_V70=off` |

## Row 2. survceilfloor (survival soft-lock)
| | |
|---|---|
| Run | K4 rows\PC_ROW_SURVCEILFLOOR.bat |
| Expected | `SURVCEILFLOOR PASS` SF1-6; off FAIL SF1 SF2 SF4; `SURVADMIT RESULT PASS` |
| Tolerance | none |
| A fail means | the wave ceiling can stall the wave queue (no new wave) |
| Flip OFF first | `REACH_SURVCEILFLOOR_V70=off` (then the old ceiling rule is back; the soft-lock can return late in the game) |

## Row 3. CT3 crash guard
| | |
|---|---|
| Run | Git Bash: `tests/v70crashtrail/run.sh` |
| Expected | `CRASHTRAIL GAUGE: PASS`, exit 0; FAULTW/FAULTM rows show code 0xc0000005 and a .dmp |
| Tolerance | none |
| A fail means | a native crash leaves no trail/dump: we would be blind on a demo crash |
| Flip OFF first | `REACH_CRASHTRAIL_V70=off` only if the guard itself crashes the game; otherwise keep it ON and send the log |

## Row 4. CT2 Windows guard
| | |
|---|---|
| Run | Git Bash: `WINFAULT_EXE=<K4 rows>/win_fault.exe tests/v70crashtrail/win_guard.sh arm` |
| Expected | `WINGUARD: PASS (arm)`, exit 0 |
| Tolerance | none |
| A fail means | the Windows fault filter is not installed in this build |
| Flip OFF first | as row 3 |

## Row 5. gearspawn (Lance pad spawn)
| | |
|---|---|
| Run | tests\v70gearspawn\PC_ROW_GEARSPAWN.bat "%GODOT%" |
| Expected | free pads PASS, blocked pads PASS, `RED OK` |
| Tolerance | none; "no level free spot" = send the log (map data, not code) |
| A fail means | a bought craft can spawn into another body |
| Flip OFF first | `REACH_GEARSPAWN_V70=off` |

## Row 6. Gemini 3/5 (bomb roof, splash starve, survival peak)
| | |
|---|---|
| Run | K4 rows\PC_ROW_GEMINI_3_5.bat "%GODOT%" |
| Expected | `BOMBROOF RESULT: PASS` + `RED OK`; `SPLASHSTARVE RESULT: PASS` + `RED OK`; `SURV-PEAK: PASS` with 0 SCRIPT ERROR |
| Tolerance | none |
| A fail means | bombs through roofs, or splash damage starving the frame at the survival peak |
| Flip OFF first | the switch the failing row names (BOMBROOF: `REACH_BOMBROOF_V70=off`; SPLASHSTARVE: `REACH_SPLASHCAP_V70=off`, GUESS on the env name: check the row log's header) |

## Row 7. Bastion (G21b)
| | |
|---|---|
| Run | tests\v70bastseat\PC_BASTION_ROWS.bat |
| Expected | G1-G4 ON exit 0, reds exit 1; B1-B3 RESULT PASS; X1 exit 0 (clean shutdown) |
| Tolerance | R1 R6-FLOOR and F1 frame numbers are REPORT rows (cloud R6-FLOOR failed 5,255/13,661 points over 2 cm on a stand-in; the real R6 glb is on the PC) |
| A fail means | G: a Bastion seat/view/ramp rule broke; X1 != 0: quitting with a Bastion in the game crashes |
| Flip OFF first | the failing gauge's switch: `REACH_BASTVIEW_V70`, `REACH_BASTGUNNER_V70`, `REACH_BASTRAMPS_V70`, `REACH_BASTIONR6_V70` (=off) |

## Row 8. C22 flyinfog (fly-in fog + terrain morph)
| | |
|---|---|
| Run | K4 rows\FLYINFOG_AB.bat -Godot "%GODOT%" (2 rounds) |
| Expected | ON p95 <= 16.7 ms; ON median <= OFF median +5 %; draws <= 1,000 (chunk draws up to ~394); memory <= OFF +64 MB |
| Tolerance | as written; + look at one still: no ground "chunks popping in" on the fly-in (Costa's G21b words) |
| A fail means | v7d changed the vertex shader order (baked ground patches are no longer morphed): a visual difference at patch edges = this; a frame miss = the morph cost |
| Flip OFF first | `REACH_FLYINFOG_V70=off` |

## Row 9. JOLT71 (Jolt default for G22)
| | |
|---|---|
| Run | tests\v70joltbody\PC_ROW_JOLT71.bat (the updated row from the Jolt findings when it lands) |
| Expected | A `JOLTBODY: PASS` (JB-COST may SKIP if the tick is over 2 ms), red FAIL JB-STATIC; B `GOLDENENGINE: PASS`, red FAIL GE-JOLT, GE-SPLIT; C Jolt ON frame mean <= 1.05 x Godot Physics; des_skirmish FIGHT row shots > 0 AND kills > 0 on both engines |
| Tolerance | C: 5 % |
| A fail means | C over 5 %: Jolt is slower than the fallback on this scene; shots 0: the row compares nothing (re-run is void) |
| Flip OFF first | `REACH_JOLTBODY_V70=off` (kinematic soldier bodies on Jolt, as before). If C still fails: G22 ships with Godot Physics (the fallback) and the Jolt default waits |

## Row 10. wavemix (armour + transports in the waves)
| | |
|---|---|
| Run | tests\v70wavemix\PC_ROW_WAVEMIX.bat (N 6, 180 s, ABAB) |
| Expected | ON p95 <= 16.67 ms; draws <= 1,000 |
| Tolerance | ON-OFF p95 and memory deltas are information for Costa, not a bar |
| A fail means | Bombardiers/Millipedes push the frame over the bar |
| Flip OFF first | `REACH_WAVEMIX_V70=off` |

## Row 11. wavevar (wave variety)
| | |
|---|---|
| Run | K4 rows\PC_ROW_WAVEVAR.bat (540 s per arm) |
| Expected | gauge 6 rows PASS, `-- off` FAIL; ON prints WAVEVAR lines at 9:00, 12:00, 13:30, 15:00, 17:00, OFF none; ON p95 <= 16.67 ms; draws <= 1,000 |
| Tolerance | wave times +-5 s (GUESS: frame-rate dependent clock) |
| A fail means | no variety (lines missing) or a frame miss at a variant wave |
| Flip OFF first | `REACH_WAVEVAR_V70=off` |

## Row 12. C20 v2 soldier cap 200
| | |
|---|---|
| Run | K4 rows\C20_SOLDIERCAP_V2.bat -Godot "%GODOT%" (3 rounds, NO -Apply) |
| Expected | at n=200: frame_mean <= 8.33 ms AND p95 <= 16.7 ms |
| Tolerance | none (all 3 rounds) |
| A fail means | 200 does not fit: the cap stays 140 (no flip needed; 140 is the shipped value). R6 cloud proxy: 200 vs 140 = +28 % p95; PC guess 200 = mean ~19 / p95 ~33 ms, so a FAIL is likely (GUESS) |
| Flip OFF first | nothing: unlocking 200 is a separate deliberate `-Apply` run only after a PASS |

## Row 13. H4 flight feel (59 rows)
| | |
|---|---|
| Run | K4 rows\RUN_FLIGHTFEEL.bat -Godot "%GODOT%" |
| Expected | exit 0 = no FAIL/TIMEOUT; results.json; 2 rows by hand (H4 README) |
| Tolerance | TIMEOUT on a loaded PC: rerun that row once with `-Only <row>` |
| A fail means | a craft breaks Costa's flight rule (no assists; jets stall) or a stall table value |
| Flip OFF first | the row's craft switch named in results.json; for stall rows `REACH_STALLREVIEW_V70=off` (GUESS name: check the row) |

---
## v7d rows (new in v7d; each switch ON, off line in the bat)
### Row 14. Full v70 tier with real art (K1 owed)
| | |
|---|---|
| Run | `ci\verify.sh --v70` (or `python -I ci\v70_tier.py -j 2 --out logs\tier`) |
| Expected | `V70TIER RESULT GREEN`: every row OK, `six_hold_v69` NOTRUN unless `--with pc` |
| Tolerance | none. The 14 rows that fail in the cloud (aitells, basegunsnd, craftgunsnd, deathsnd, desert_nospirit, drivetop, engoff, engoffsand, fogdark, hawkfix, heatmap, hovernoboost, mothfx, tackey) fail there only on missing art and MUST pass here |
| A fail means | one of those 14 on the PC = a real bug (they are cloud-blind); any other row = a v7d regression |
| Flip OFF first | the failing row's switch (row name = switch; `REACH_<NAME>=off`) |

### Row 15. Golden 6/6 (G22 record)
| | |
|---|---|
| Run | `python -I tests\golden\run_golden.py check` |
| Expected | 6/6 PASS against RR-V7B-V7C, OR boot_world moves only by v7d switches (cloud: v7d = 0 boot_world nodes on the stand-in rig) |
| Tolerance | boot_world: longrun +54 parked-pool nodes is already in RR-V7B-V7C. Any other boot_world move: find it by setting one v7d switch false in data (the runner strips REACH_ env) |
| A fail means | hit_table/damage_table/soldier_trace change = gameplay change: STOP, send the diff |
| Flip OFF first | the switch whose data flip removes the move; record a new golden only with a written reason |

### Row 16. I4 dropoff + shellfeel
| | |
|---|---|
| Run | QUEUE_NEXT/I4_TRANSPORT_SHELL/PC_ROW_I4.bat |
| Expected | the row's own PASS lines (Millipede squads unload and join the attack; Bombardier shells arc and land on the aim) |
| Tolerance | squad drift distances are report-only (cloud drifted outward on stand-in nav) |
| A fail means | transports drop squads that idle, or tank shells fly flat |
| Flip OFF first | `REACH_DROPOFF_V70=off`, then `REACH_SHELLFEEL_V70=off` |

### Row 17. survcapdata
| | |
|---|---|
| Run | J8_SURVCAP/PC_ROW_SURVCAPDATA.bat |
| Expected | row PASS; survival caps read from data/v70/survcapdata.json (same values as the old code) |
| A fail means | wave caps differ from before |
| Flip OFF first | `REACH_SURVCAPDATA_V70=off` |

### Row 18. firsthelp (first-time player)
| | |
|---|---|
| Run | M4_FIRSTTIME/PC_ROW_FIRSTHELP.bat (headless gauge + a windowed walk) |
| Expected | gauge FH1-5 PASS; by eye: 0 reticles and no weapon panel while the shop/requisition is open; fps readout not over the panel |
| A fail means | HUD clutter over the shop |
| Flip OFF first | `REACH_FIRSTHELP_V70=off` |

### Row 19. ghoststep + ghostshake (joiner sees mortar shells)
| | |
|---|---|
| Run | N7_LANCHECK/WMPAIR/PC_ROW_GHOST.bat; then two machines: laptop joiner at the firebase in the endless start |
| Expected | `WMP-VERDICT PASS` (cloud: 23 of 25 shells burst, 2 in flight at the end); by eye: shells arc in, burst, camera shakes |
| Tolerance | >= 80 % of shells burst (GUESS from 23/25) |
| A fail means | shells hang at the muzzle on the joiner (the bug this fixes) |
| Flip OFF first | `REACH_GHOSTSHAKE_V70=off` (shake only), then `REACH_GHOSTSTEP_V70=off` (brings the hang back: then it is a NO for the demo) |

### Row 20. netinterest (per-joiner snapshot thinning), M7-SOAK
| | |
|---|---|
| Run | host + joiners in a fight (6-player soak or N4 rehearsal) |
| Expected | joiners see far soldiers move about once a second past 450 m, near ones every snapshot; host send +0.45-0.8 ms per snapshot (cloud) |
| Tolerance | host send cost <= +1 ms (GUESS) |
| A fail means | far soldiers "teleport" or freeze on joiners |
| Flip OFF first | `REACH_NETINTEREST_V70=off` |

### Row 21. Exit paths (hostbye, exitlift) on two machines
| | |
|---|---|
| Run | tests/v70exitpaths/ep_pair.sh <label> <port> EP_MODE=quitlobby, then EP_MODE=pilotdeath (or the same by hand on two machines) |
| Expected | EP-QUITLOBBY PASS (joiner told "the host closed the game", no retries); EP-PILOT-RIDER PASS (rider gets out of a pilotless craft that came down) |
| A fail means | lobby joiners retry a gone host / riders stuck in a landed craft |
| Flip OFF first | `REACH_EXITLIFT_V70=off` for the rider case. hostbye: off alone changes nothing (autorejoin sends the same bye) |

### Row 22. savehard (settings never lost)
| | |
|---|---|
| Run | by hand: move a volume slider for 2 s in the Esc menu, quit at once |
| Expected | fps_settings.cfg holds the new volume (flush on close) |
| Flip OFF first | `REACH_SAVEHARD_V70=off` |

### Row 23. envgate (exported build only)
| | |
|---|---|
| Run | exported exe started from PLAY_SAFE.bat, then from SURVIVAL_JOIN.bat, then the Tests menu |
| Expected | every row in the Tests menu still launches its env (MENU 186/186 in the cloud); a stray REACH_ name set by hand is dropped (log line) |
| A fail means | a launcher's env is dropped = a feature silently OFF |
| Flip OFF first | `REACH_ENVGATE_V70=off`; developers: REACH_DEV_CONTROLS=on bypasses it |

### Row 24. Frame A/B for the CPU savers (fxbuf, aihot, skinjob, walkin perfload)
| | |
|---|---|
| Run | AIBUDGET 100 and 200 soldiers + one firefight, ON vs each `=off` line |
| Expected | ON frame mean <= OFF (they only remove work: fxbuf 1 upload per batch, aihot 3 vs 46,101 query objects, skinjob 14.6 -> 6.3 ms per capture, walkin 36,000 -> 2 loads) |
| Tolerance | ON <= OFF + 2 % (noise) |
| A fail means | the saver costs more than it saves on the PC (thread pool overhead for skinjob is the likely one) |
| Flip OFF first | `REACH_SKINJOB_V70=off`, then `REACH_AIHOT_V70=off`, `REACH_FXBUF_V70=off` |

### Row 25. LAN rehearsal (N4) + beaconbind
| | |
|---|---|
| Run | Git Bash: `GODOT=<exe> bash tests/v70n4/n4_run.sh pc` (host + 5 joiners), then reds `REACH_NET_MAX_PLAYERS=4` and `REACH_HOSTLOST_V70=off` |
| Expected | logs/n4_pc/n4_result.json 10/10 PASS (join order, start, buys seen by all, wave seen by all, J5 leave + rejoin, host quit, exits 0); reds fail JOINORDER/START and HOSTQUIT |
| A fail means | a LAN demo step breaks; use P5B SAFE_HOST/SAFE_JOIN for LAN, never the single-player PLAY_SAFE (it turns VEHNET/SURVNET off) |
| Flip OFF first | the switch the failing row names in its log; beacon problems: `REACH_BEACONBIND_V70=off` |

### Row 26. Orbital strike in G22 (R1 decision)
| | |
|---|---|
| Run | strike gauge `tests/v69strike/game.gd -- --arm=open` + one lance in play |
| Expected | STRIKE-OPEN PASS; designator shows on the camera, laser to the aim point, lance fires |
| A fail means | the strike crashes or costs frames (R1's reasons to ship it OFF) |
| Flip OFF first | `REACH_ORBITALOPEN_V70=off`. Note (Q4): every shipped bat sets REACH_STRIKE_V69=off, so the designator never shows in the demo unless that line goes |
