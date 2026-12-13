# K3 PC ROWS RUNBOOK (13 Dec ~18:55Z, cloud). Ranked: most important first. Fiction: a video game.
Tree for every row: 8d973774 + main 895bbfae + I5 v3 (+ B7 bounce diff), imported. `G` = the PC's Godot 4.7.2 exe. Run from the tree root.
Times are **guesses** (not measured on the PC), including load time. "ON" = the data default; "red" = the env var shown set to off.
Rows 1-5 are the LAN lane (LAN test 19-20 Dec): run them first if the lock is short.

| # | Row (item) | Machines | Est. | Pass looks like |
|---|---|---|---|---|
| 1 | Real LAN pair, joiner drives (E1 drivewall) | PC host + laptop joiner | 15 min | NET-VEH-DRIVE and NET-VEH-SMOOTH PASS, no `DRIVEWALL refused` line |
| 2 | Real LAN pair, respawn far from base (B2 respawnsync) | PC + laptop | 10 min | no snap back after respawn, hits count |
| 3 | Real LAN pair, REJOIN (A3 heldtoken) | PC + laptop | 10 min | REJOIN PASS: same name = same body, new name = new body |
| 4 | Real LAN pair, host flying Drawbridge at join (A4 frozenfix) | PC + laptop | 10 min | joiner sees the Drawbridge move, not frozen |
| 5 | Real LAN pair, joiner walks far (A1 remotewatch) + host restart (A2 beaconfirst) | PC + laptop | 15 min | tiles build round the far joiner; rejoin finds the new address |
| 6 | Windowed desert boot (F2 loadgate, CRV17/11 safecfg) | PC | 5 min | `DESLOAD lifted after ~53 s (done ...)`, no SCRIPT ERROR; settings saved and reloaded |
| 7 | AIBUDGET 100 soldiers, poseskip ON vs off (CRV17B/4) | PC | 20 min | ms per tick lower ON; prints the real share of still soldiers |
| 8 | Storm first strike ABAB (CRV17B/12 stormwarm) | PC | 20 min | 0 strike-time program builds; STORMWARM_V70 line gives N and ms |
| 9 | GPU cost of the player's vehicle shadow (CRV17/5 seatshadow) | PC | 10 min | frame ms ON vs off within noise (one extra shadow caster) |
| 10 | Survival bomb salvo (CRV17B/5 blastq) | PC | 10 min | no frame spike on a 6-bomb salvo; ON ≤ off |
| 11 | Requisition gauges with requisition_v65 on (CRV17/16) | PC | 25 min | REQVAR / VEHCREW / VEHDMG rows PASS on the desert (no 'grid' error) |
| 12 | Sniper at 350 m (F4 farhitnow) | PC | 10 min | ON: a hit at the card centre counts; off: misses by ~0.5 m |
| 13 | 3 h memory soak (CRV17/3 reapcap) | PC, unattended | 3 h | memory plateaus; run last or overnight |

## Commands (copy-paste; Windows cmd, from the tree root)
**1. E1 joiner drive (LAN).** Host on the PC with the LAN host bat the PC uses (not in the tracked tree; only tools/buildloop/bats_lan/SURVIVAL_JOIN.bat is), joiner on the laptop with SURVIVAL_JOIN.bat. Gauge version on one machine:
`"%G%" --headless --path . --script res://tests/v67vehnet/veh_pair.gd` (host and joiner per the file header; rows NET-VEH-DRIVE / NET-VEH-SMOOTH). Red: `set REACH_DRIVEWALL_V70=off` on the host (expect the same PASS: the red here only shows nothing new is refused).
By hand: joiner drives the Bull 30 s across rough ground; the host log must have no `DRIVEWALL` refusal and the joiner no rubber-band.
**2. B2 respawn (LAN, by hand).** On the joiner: jump off something high (or walk into your own strike) far from base, respawn, fire at a soldier. Expect no snap back and hits count. Red: `set REACH_RESPAWNSYNC_V70=off` on both: the snap back shows.
Headless version (each line in its own console): the two godot lines of tests/v70respawnsync/run_pair.sh, port 24900.
**3. A3 REJOIN (LAN).** `tests/v67net_core/net_core.gd` REJOIN row on the real pair (host PC, joiner laptop; header of that file). Drop the joiner, rejoin with the same name, then with another name. Red: `set REACH_HELDTOKEN_V70=off`.
**4. A4 frozen Drawbridge.** Host takes off in the Drawbridge, then the laptop joins. Expect the joiner sees it moving. Red: `set REACH_FROZENFIX_V70=off`.
**5. A1/A2.** Joiner walks 1.5 km from the host: ground keeps building under it. Then restart the host (its address changes), keep a fresh mailbox file, run SURVIVAL_JOIN.bat with no argument: it finds the host. Reds: `REACH_REMOTEWATCH_V70=off`, `REACH_BEACONFIRST_V70=off`.
**6. Windowed boot.** `PLAY_DESERT.bat` (windowed). Expect `DESLOAD lifted after ~53 s (done ...)` (the cloud's llvmpipe needs ~220 s; the PC should not change). Change one setting, quit, start again: the setting stays. Red: `set REACH_LOADGATE_V70=off`.
**7. AIBUDGET.** `"%G%" --headless --fixed-fps 60 --path . --script res://tests/v63/aibudget/aibudget.gd -- --n=100` then the same with `set REACH_POSESKIP_V70=off`. Report the ms per tick of both and the still-soldier share (the gauge's 86% is guessed).
**8. Storm ABAB.** N18 `fps21_strike.gd` on top of 04F, ABAB with `REACH_STORMWARM_V70` unset / off. Expect 0 program builds at strike time ON, plus the STORMWARM_V70 N and ms line.
**9. Seatshadow GPU.** Windowed, sit in a Warthog 60 s in the desert; read the frame log ON vs `set REACH_SEATSHADOW_V70=off`.
**10. Blastq.** Survival round with bombers; read the frame log on a salvo, ON vs `set REACH_BLASTQ_V70=off`. Cloud: ~0.4 ms per 6-bomb salvo before the fix.
**11. Requisition.** With requisition_v65 on (buy_01 step d):
`"%G%" --headless --fixed-fps 60 --path . --script res://tests/v58/test_reqvar.gd -- --arm=player --veh=warthog_gauss` (and warthog_rocket, warthog_troop, gungoose),
`... tests/v58/test_vehcrew.gd -- --arm=seat`, `... tests/v58/test_vehdmg.gd -- --arm=blow --target=ghost`. Red: `set REACH_CRV16_DESERTROUTE=off` gives the 'grid' SCRIPT ERROR.
**12. Sniper.** Shoot a running soldier 350 m out at the card centre, 10 shots ON and 10 with `set REACH_FARHITNOW_V70=off`; compare hits.
**13. Soak.** `PLAY_DESERT.bat`, survival, leave 3 h; log process memory every 5 min. Red: `set REACH_REAPCAP_V70=off` (grows).

## Sources (owed lines these come from)
CRV17C/E1, B2, A3, A4, A1, A2, F2, F4 READMEs; CRV17/3, 5, 11, 16; CRV17B/4, 5, 12; CRV17C/I1/CUT_NOTES.md.
Checked in the tree: PLAY_DESERT.bat and tools/buildloop/bats_lan/SURVIVAL_JOIN.bat exist; REACH_POSESKIP_V70, REACH_BLASTQ_V70, REACH_DRIVEWALL_V70 are the names the readers use. The host bat is the PC's own (not tracked). Times are guesses.
