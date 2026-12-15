# CRV-03 findings -> fixes (for CRV-04; PC main e7219965 = cdd5b0f4 + REVIEW_STACK v2)

Reviewers: G = Gemini, A = Astra. Paths are relative to /mnt/project-files. CV = crv17c, CV04 = crv17c/CRV04, QN = crv17c/QUEUE_NEXT. Status and "landed" are only what a handback states. I did not check git or the PC. Handbacks were written on cloud trees (3b73c817, fec5a422, cdd5b0f4), so "unknown" means no file says it reached e7219965.

| # | finding (CRV-03 file:line) | rev | fix (handback) | status per handback | landed on PC main? |
|---|---|---|---|---|---|
| 1 | 6-seat cap refuses the 7th player (net.json:7, session.gd:94-98,119,437) | G1, A1 | none found | open | no |
| 2 | Joiner craft/door-gun/Vulture/Lance weapons do no networked damage (l2feel/loader.gd:51-63, craftguns.gd:204) | G2 | joinhit_v70 + 6f damage claims: QN/Q6/HANDBACK.md, QN/Q7/HANDBACK.md | ON; pair soak passes; real two-machine check owed | per handback: on fec5a422. After that, unknown. |
| 3a | Soldiers throttled far from host (desfarall.json:4, desfar.gd:69) | G3, A3 | desfarall_v70: CV04/D/OFF/desfarall_v70/STATUS.md | ON (data); gauge PASS, red FAIL; PC LAN frame row owed | per REVIEW_STACK/STACK_ORDER.md row 53: in stack v1. e7219965 unknown. |
| 3b | Rock colliders only near host (desert_game_node.gd:579-614) | G3 | rockall_v70: CV04/D/OFF/rockall_v70/STATUS.md | ON; PC LAN frame row owed | per STACK_ORDER row 66: in stack v1 |
| 3c | Walkers 1/4 rate, vehicles idle far from host (walker.gd:65-91) | G3 | none found | open | no |
| 4a | Joiner kills credited to host; points unreplicated (points.gd:6-7, world.gd:1392) | G4 | killcredit_v70 + killfeednet: CV/KILLCREDIT_ON/README.md; sync part: CV04/B/HANDBACK.md | ON; gauge PASS, red FAIL; real LAN pair KCSYNC PASS | per handback: on 3b73c817 (sync). Flip ON: unknown for e7219965. |
| 4b | Joiner Marine buy spawns local-only (req.gd:448) | G4 | marinelan_v70: CV/Q14/Q14_MARINELAN_handback.md; follow: Q14b_FOLLOWLAN_handback.md | DONE, ON; walk row owed on PC | unknown |
| 4c | REQBUY skips host credit check (req.gd:464,488) | G down (Net) | reqpoints_v70: CV/V2_c/README.md; in the Monday PLAY_SAFE list (CV/MONDAYSTACK2/APPLY_ORDER.md); strikepay_v70: CV/Q14R5/U3/v2/README.md | ON; gauge buy_spam (red = switch off) | unknown. V2_c came in the Monday stack, which CV04/A/HANDBACK.md calls "never landed". |
| 4d | Bastion walk-in buy skips LAN forwarding (req.gd:454, walkin.gd:18,40) | A4, G4 | none found. "Bastion trio" (CV/Q14R5/PC5/HANDBACK.md) is vehicle rows, not this. | open | no |
| 4e | One air-pad aircraft per hull (factory_air.gd:49) | G4 | none. QN/Q14 handback: "a factory fix, not a quick win". | open | no |
| 5 | Unchunked T_SNAP / T_VSNAP above MTU (world.gd:728-774, vehnet.gd:500-509) | G5 | snapchunk_v70: CV04/B/HANDBACK.md (6,057 B -> 1,193 B); vsnapchunk_v70: QN/Q29, STACK_ORDER row 9 | ON; gauges PASS, red FAIL; host cost +0.2-0.3 ms/snapshot, PC timing owed | vsnapchunk: stack v1. snapchunk: unknown. |
| 6a | Stale reach_sight 1.0 DLL falls back to script (G down: Perf, Files; A6 down) | G6, G10 | SIGHTGATE: CV/Q14/PCRED4/README.md; DLL install row A4 in QN/Q27/PC_ROWS_2026-12-14.md | sightnative_v68 ON behind the 1.2 gate; new DLL still has to be installed on PC | per QN/R3_15 README: in stack v2. DLL install owed. |
| 6b | Perf gate skipped in BUILD_RESULT.json | G down (Perf, Measuring) | jobs CRV04 E (build pin) and G (timers): crv04/INDEX_CRV04_JOBS_2026-12-14.md. No handback in my search area. | unknown | unknown |
| 6c | ReachPose/ReachCapsules 0 callers; CPU skinning in GDScript (crowd.gd:251-307) | G6 | not removed; code entries, expiry v73: CV04/D/HANDBACK.md | open, by design | n/a |
| 7 | Troop-bay slide; optimistic seat entry ejects loser (aboard.gd:13, controller.gd:39) | G7 | seatconfirm_v70: CV04/B/HANDBACK.md; seat race: CV/Q14R5/U4. Bay slide: none found. | seat part ON, gauge | unknown |
| 8a | Host memory: squad.pending 5.2 M entries / 10 min | G8 | sharecap_v70: QN/R3_17_HOSTMEM/HANDBACK.md (839 vs 1,338 MB at 10 min) | DONE, default ON | per STACK_ORDER row 127: in stack. e7219965 unknown. |
| 8b | Uncapped net/combat arrays, shape cache (world.gd:880-892,1041) | G8, A9 | growcap_v70 (15 caps): CV/Q14R4/T2/HANDBACK.md; netcap_v70: CV04/D/OFF/netcap_v70/STATUS.md | ON; netcap pair 70 vs 1,191 | growcap: in cdd5b0f4 (QN/R3_15 README). netcap: stack v1 row 65. |
| 8c | ENDLESS +38 MB/min with Titan Beetles | follow-up | QN/R2H | OPEN (QN/R3_15 section 7) | no |
| 8d | u16 net_id wrap | G8 | none found | open | no |
| 9a | Host quit freezes joiners, UI hidden (lobby.gd:34) | G9 | hostlost_v70 (MON_2), named in Q14 handback; no own handback here | landed OFF until timed | unknown |
| 9b | UNSC AI shoots through joiners (brain.gd:1649-1653) | G9 | friendline_v70: CV04/D/OFF/friendline_v70/STATUS.md | ON (data); gauge PASS, red FAIL | unknown |
| 9c | Late join leaves controls frozen (world.gd:410,551) | A5 | joinspawn (MON_3), frozenfix; no handback here | unknown | unknown |
| 9d | save_settings() wipes [feel] (demo.gd:722-733) | G down (Save) | settingsmerge_v70: CV04/C/HANDBACK.md | ON | per handback: on 3b73c817 |
| 10 | raw_bundle.pck has no sha sidecar (friendpack.gd:60-62) | G10 | packsign_v70: CV/Q14R7/W6/HANDBACK.md row 90 | ON diff ready but HELD until a cut ships raw_bundle.pck.sha256 (else the PC's own build refuses it). PC row PACKSIGN-CUT. | no (held) |
| 11 | Hardcoded OneDrive paths in .bat; hand-copied JOIN.bat | G10 | batdrift/batenv (MON); no handback here | unknown | unknown |
| 12 | 80-enemy survival cap holds ships (survival_waves.json:97, surv.gd:216) | A2 | survadmit_v70: CV04/D/OFF/survadmit_v70/STATUS.md | OFF, HOLD: +48 live enemies cost frames. Needs PC row; flip diff 139b297c. | OFF |
| 13 | Respawn without host-confirmed death; NaN yaw (world.gd:857, respawnsync.gd:97-132) | A6, G down (Net) | respawnauth_v70: CV04/A/HANDBACK.md | ON; 6/6, 4 reds FAIL | per CV/Q14R5/U3/v2/README.md: in cdd5b0f4 |
| 14 | 4 T_INPUTs per tick = 4x speedhack (world.gd:568-580); short input dropped (A7) | G down, A7 | cmdbudget_v70 (CV04/A); inputkeep_v70 already on main | ON; x4.08 -> x1.01 | in cdd5b0f4 (same README) |
| 15 | Server binds 0.0.0.0 (session.gd:109) | G down | lanbind_v70: CV04/A/HANDBACK.md | ON | in cdd5b0f4 |
| 16 | Second LAN game captures auto-joins (beacon.gd:123,142) | A8 | beaconpick_v70: CV04/B/HANDBACK.md | ON; 5/5 | per handback: on 3b73c817 |
| 17 | Slow client enters before warm-up ends (loadgate.gd:51) | A10 | none found | open | no |
| 18 | Save safety (heldtoken.gd:44-46, payload.gd:96, saveblobsha.gd:44, safe_cfg.gd) | G, A | cfgmigrate, heldatomic, shastamp, payloadmig: CV04/C/HANDBACK.md | ON; 16/16, reds FAIL; PC golden owed | unknown (diff is on 3b73c817) |
| 19 | 735 switches with no owner; seatshadow.json:4 text wrong | G, A | swreg register: CV04/D/HANDBACK.md; CV04/D/OFF_BACKLOG.md | register DONE; fold of 585 and retire of 37 arms waited on Costa | swreg green on v2 (QN/R3_15). e7219965 unknown. |

## Still open
- #1 six-seat cap (both reviewers' top item): no job or handback. Same cause as #12.
- #4d Bastion walk-in buy bypasses LAN forwarding (req.gd:454): not claimed fixed anywhere.
- No fix found: #3c, #4e, #8d, #17, and the troop-bay slide in #7.
- #12 survadmit_v70 OFF (PC row); #10 packsign_v70 held; #8c ENDLESS memory growth; #6c unwired C++ kept on purpose.
- Rows marked unknown depend on handbacks outside the folders I searched: MON_1..5, CRV04 E/F/G, the CRV-03 quick-wins handback. Check those, or the repo, before trusting any "landed on e7219965".
