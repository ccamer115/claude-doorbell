# REFILL 26 PAIRSOAK: combined Monday stack, real-ENet pair soak (Claude2 6f thread, cloud). Fiction: a video game.

## RE-RUN 14 Dec ~00:00-01:05Z: MONDAYSTACK2 01-23 + respawnonce_v70 (respawnfix/), ON vs PLAY_SAFE, with O2 rows
Tree /root/ms2 at 957f0849 (= the 13 Dec tree + 22_o2hit + 23_ff3fix, each plain git apply), plus respawnfix/respawnonce_v70_on_MONDAYSTACK2.diff.
- **ON** = data defaults + REACH_KILLCREDIT_V70=on + **REACH_O2HIT_V70=on** (both data default off).
- **PLAY_SAFE** = the same 29 Monday-stack switches off as before, plus RESPAWNONCE, O2HIT and FF3FIX off (32).
  - This is the Monday-stack PLAY_SAFE, the same definition as the 13 Dec run.
  - The full MONDAYSTACK2/bats/PLAY_SAFE.bat is a different game: V68_2 single player, with strike, respawnsync and baserespawn off. ps_soak.sh can read it with PS_SAFE_BAT=<path>, but that was not run.
- **Harness changes (both arms):**
  - **O2 rows.** The grenade (grenade_frag) and the Scorpion shell now call `o2hit.note(gun, burst, burst)` right before the proxy's take_damage, the way arms_v58 and l2feel hurt_soldier do, with the burst 1.5 m from the victim's chest.
  - The tank row now uses the game's real shell label **tank_shell** (shellkill.gd). 13 Dec used vehicle_blast.
  - SUM lines now carry the o2hit and respawnsync stats.
- Runs: logs/ps_on2, ps_safe2, ps_on3 (ON repeat). Table: count_table_on2_vs_safe2.md.

| row | ON (on2 / on3) | PLAY_SAFE (safe2) | verdict |
|---|---|---|---|
| **two overlapping strikes (A and B on their own feet, same cycle)** | **1 death + 1 respawn each** (on2 369.0/376.0, on3 368.8/375.8); host respawnsync once_skipped **2** in both runs | 1 death each, once_skipped 0 | **FIXED** (13 Dec ON: 2 deaths each) |
| other deaths | on3: A and B each die once more at 429 s and respawn 7 s later (single deaths, cause not in the filtered log; GUESS Amalgam fire at the courtyard) | none | single deaths, no repeat |
| **O2 frag** (A 4, B1 4, B2 2 claims) | host o2 ok_grenade_frag **8** (on2 and on3), kills 4/2/2 | kills 4/2/2, 0 refused (GUESS: the old rifle rule passed them on the last rifle round, as 6f-7 did on 13 Dec) | **O2 path works**; same kill count |
| **O2 Scorpion shell** (A, driver seat) | all refused "o2 no shell gun in that seat" (44 / 35) | all refused "not from the body" (73) | **cloud artifact (GUESS, code-backed):** vehicle_v58 fills rounds_cfg only when the model's turret node is found (vehicle_v58.gd:423), and the cloud Scorpion is a placeholder glb. **Owed to the laptop/PC** |
| O2 craft gun on soldiers | not run | not run | the soak has no UNSC craft to fly; covered only by g_o2hit.gd |
| rifle, chat, rejoin, buy, kill feed, killcredit, Banshee AirDmg | as 13 Dec | as 13 Dec | equal or intended, as before |
| seat swap (Rocket Warthog) | boarding "own -1" x3 | same | harness, as before |
| **host frames** | on2 5,498, on3 5,485, then on4 **16,805**, on5 **12,871** | safe2 12,052, safe4 14,708, safe5 9,964 | **noise, no ON drop**: host alone ON = SAFE (59.1/57.0 vs 58.4/58.2 fps); per-minute fps alike. See framedrop/FRAMEDROP.md. Real fps owed to the PC |
| checkpoints (alive Amalgam) | joiners = host + 2 at every checkpoint | same | no drift (count compare only, as before) |
| SCRIPT ERROR families | same families as 13 Dec | same | cloud noise |

## FIRST RUN 13 Dec 22:43-23:35Z (kept for the record)

## Tree (/root/ms2, MONDAYSTACK2/APPLY_ORDER.md order, every step plain `git apply`, clean)
632d22b4 (8d973774 + main 895bbfae + I5 v3) + MAIN_be98dcaf + N1b + diff03 + seatbool + Z1 + Z3_both + **MONDAYSTACK2_combined_on_cutbase.diff** (patches 01-18: I3, MONDAY_STACK, M1FIX, V2 a-e, L8 v2 6f, EE1_ALL, killcredit AFTER_6F, KILLFEEDNET, ...) + **FF1 ff1fix + seatrole + driveseq** (not in MONDAYSTACK2; applied clean on top). tree_commits.txt.
Cloud stand-ins: placeholder glbs/req pictures, flat ground (y -50), Linux .so. REACH_STRIKE_V69=on in both arms (the own-strike row needs it).
- **ON** = LAN bat (SURVIVAL_JOIN.bat) + data defaults + REACH_KILLCREDIT_V70=on (data default off).
- **PLAY_SAFE** = the same + every Monday-stack switch =off (29: RESPAWNHOLD AIRCLAIM BLASTBUDGET CHATRATE CHATROLE CTLROLE DRIVEPACE DRIVESEQ FF1FIX HITBUDGET INPUTBUDGET INPUTFLOOD KILLCREDIT KILLFEEDNET LIFECOUNT PARKSIDE RENAMELOCK REQPOINTS RESPAWNPROOF ROCKFADE ROCKVARY SALVOBANK SALVOCLAIM SAVEFALLBACK SEATGUN SEATROLE SMALLBUDGET STORMQ TOKENKICK; env_v70.txt per arm).

## Script (script/ps_soak.sh + ps_soak.gd, 12 min of fight on the host clock, 60 s cycles, seconds 48-60 quiet, checkpoint at 56)
- Host + joiner A (stays) + joiner B (plays 3 cycles, clean leave, rejoins 25 s later).
- The host keeps 3 standing Amalgam grunts by each joiner and parks a Scorpion, a Rocket Warthog and a Banshee by A.
- The joiners use the real joiner paths:
  - rifle: player_shot, then the proxy's take_damage -> HIT claim;
  - grenade: burst point as from_pos;
  - tank shell: "vehicle_blast" from the Scorpion seat;
  - craft gun: AirDmg -> OP_AIRHIT on the Banshee;
  - also possession.enter / SeatV58.set_player_role (seat swap), the strike designator on their own feet, session.send_chat and req.request (LANVEH buy).
- A plan: rifle, grenade, tank, swap, craft, strike, chat, buy, rifle, grenade, rifle x4. B1: rifle, chat, grenade, leave. B2: rifle, strike, buy, grenade, rifle...

## Count table (full: count_table_on_vs_safe.md)
| row | ON | PLAY_SAFE | verdict |
|---|---|---|---|
| rifle kills (A / B1 / B2) | 9 / 3 / 10 | 4 / 3 / 5 | both arms work; many claims refused "not from the body" (486 ON, 674 SAFE), so kills per try are harness-sensitive. **Owed to PC/laptop** (real aim, not teleports) |
| grenade kills (A / B1 / B2) | 4 / 2 / 2 | 4 / 2 / 2 | equal, 6f-7 burst origin works in both (6f is unswitched) |
| tank shell (A, Scorpion seat) | 2 kills, board 1st try | 2, same | equal |
| craft gun (A, Banshee claims) | 20 sent | 20 sent | equal |
| seat swap (Rocket Warthog) | boarding refused "too far" x3 | same | **harness** (the host's copy vs the joiner's local park); worked in an earlier trial on the pre-MONDAYSTACK2 tree (seatrole sent 4 role changes, the host applied 4). **Owed to the laptop eye check** |
| own-strike death | A 1 strike -> **2 deaths**; B2 the same | 1 death each | **BUG, see below** |
| buy (LANVEH scorpion) | delivered, joiner copy made, boarding retry (cloud pad at y 0 over ground -50) | same | cloud artifact, equal |
| chat | 6 lines on the host, 2/2/5 on the joiners | same | equal |
| rejoin (B leave -> B2) | clean, plays to the end | same | equal |
| kill feed lines on joiners (kf.rx) | A 222, B1 72, B2 136; own kills read YOU (rx_mine 13/5/9) | 0 | **intended** (killfeednet_v70) |
| host feed named joiner rows (kf.named) | 27 | 0 | **intended** |
| joiner seat points on the host (book net:<peer>) | A 99400, B 99250 (start 100000; strike 500 + buy 1500 charged, kills earned) | 100000 / 100000 (nothing charged, nothing earned) | **intended** (killcredit_v70 + reqpoints_v70) |
| hit markers for someone else's hit (marker_foreign / killx_foreign) | 0 on every process | 0 | **PASS**, shooter-only |
| driveseq seq_used (host) | 17429 | 0 | **intended** (driveseq_v70) |
| host frame max | 150 ms (cap), 3926 frames > 50 ms of 14686 | 150 ms, 3816 of 13584 | equal; cloud contention (3 Godot processes on 4 cores, headless) means nothing for the PC. **Owed to PC** |
| desync (checkpoint, alive Amalgam count) | joiners = host + 2 at every one of 12 checkpoints (the +2 = the other players' bodies in the joiner's table); A = B | same | no drift. The hash compare is not valid (each joiner's table holds the OTHER players), so this compares counts only |
| SCRIPT ERROR families | Nil global_transform/position ~39k (cloud art), instantiate null 855 | same families, same size | cloud noise, equal |

## BUG (13 Dec; FIXED by respawnfix/, cause corrected there): a joiner killed by two overlapping strikes dies AGAIN the moment it respawns
- ON: A and B both call a missile salvo on their own feet in the same cycle. Both die at host s 70.5 and respawn at 77.6, then **die again 0.1 s after the respawn** and respawn at 84.7 (14 s down instead of 7). Reproduced in the full ON run (368.5 / 375.5 / 375.6 / 382.6) and in the short run ps_d_on.
- PLAY_SAFE: one death, one respawn (ps_safe).
- Bisect (short runs, same plan):

| arm | result |
|---|---|
| RESPAWNHOLD + RESPAWNPROOF + LIFECOUNT off | single death (ps_d_rsoff) |
| REACH_RESPAWNPROOF_V70=off | **still double** (ps_d_respawnproof) |
| REACH_RESPAWNHOLD_V70=off | **single** (ps_d_respawnhold) |

- So the switch is **respawnhold_v70** (CRV17C M4, fps/v70/respawnsync/respawnsync.gd skip_reconcile).
- A single normal death (A at 726.7) gives one respawn, so it needs the two salvos.
- (13 Dec GUESS, superseded: the real cause is respawnsync.host_respawn counting a death for a wounded copy; respawnhold only moved the timing. See respawnfix/README.md.) lifecount_v70 (M3, world._own_hp: "the host's death counter decides") counts the second salvo's kill on the host's copy. While respawnhold skips the reconcile, the joiner applies that second count after its own respawn.
- Verdict: **BUG** in the Monday stack (respawnhold x lifecount). Not in tonight's build (G17STACK has neither).
- PLAY_SAFE off line: `set "REACH_RESPAWNHOLD_V70=off"`.

## Not covered / owed
- (13 Dec) The FF1 O2 soldier-hit rows: REFILL 25 was not in that tree (now covered by the re-run above).
- Rocket Warthog seat swap in this tree (harness boarding).
- Real fps (PC).
