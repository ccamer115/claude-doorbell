# CRV-05-Gemini top 10: de-dup against the Astra CRV-05 risks 1-10 (in v7a) and CRV03 (Claude2 cloud, 15 Dec ~03:00Z)
Read on 11273cdc + v6 + REVIEW_STACK v7a (cloud tree /home/user/w/v7a). Gemini's old names mapped with RENAME_MAP_2026-11-30.csv (Falcon,
Dragonfly, Warthog are current names here). Verdict: **0 fully done, 5 partly covered, 5 new.** No item is a duplicate of an Astra risk.
All 10 still need work. Item 4 is a design/PC-timing hold, not a code bug.

| # | Gemini item | verdict | what already exists (and why it does not close the item) | owner |
|---|---|---|---|---|
| 1 | Ground vehicles take 1 human only | NEW | seatrole_v70 sends the live seat role, but the host keeps ONE `seats[i]` row a vehicle and refuses any 2nd human ("seat taken", vehnet.gd:580). The joiner's first claim says "driver" for a Warthog (rover has no `role`), and a joiner in the gunner seat would take the drive (vehnet.gd:1086 `seat_role == null`). | this thread (crewseat_v70) |
| 2 | Pilot exit/drop mid-flight: craft falls, LAN riders trapped | NEW | R5 netquit gauge + netred2 held-body rejoin cover the BODY, not the craft. ff3mfix carry_marines is squads. `_release` sets `occupied = _local_rider(v)` (false) with riders still aboard. | this thread |
| 3 | Dragonfly bombs pass through roofs/bridges | NEW | bombfx_v70 (Astra risk 9) only changes which impact gets full FX. `_tick_bombs` still tests `Terrain.height_at` only (surv.gd:833). | open: needs an owner |
| 4 | Survival cap 140 / 200 soldiers blow draws | COVERED BY POLICY (hold) | survceil_v70 (Astra risk 2, v7) enforces 140 on every launch on purpose; raising it is PC row C20 (Costa: "if timing says okay"). No code change without a PC frame row. | PC row C20 |
| 5 | Splash damage starved by 64 world colliders | PARTLY | SoldierHits.shape() (soldier_hits.gd:242) already splits world and soldier-box queries, but still `return out` when world results reach max_results (:250), so soldier boxes are never tested in a dense breach. Fix = test soldier boxes regardless (own budget). | open: needs an owner |
| 6 | Joiners outside the C++ brain pool; friendly fire; ignored in vehicles; Wraith credits UNSC | PARTLY | friendline_v70 (CRV03 #9b) stops UNSC AI shooting THROUGH joiners. Not covered: `publish_store` 1-player, `_shot_exclusions` without joiner proxies, LOS rays hitting a joiner's own hull, Wraith `_detonate` -1000 credit. | open: needs an owner |
| 7 | Joiner hitboxes: hitrig off, frozen poses past 60 m | PARTLY | headclaim_v70 (B10) judges head shots at the host's position-at-time; it relies on those same frozen boxes. hitrig/CrowdV66 pose freeze not touched. | open: needs an owner |
| 8 | Alt-Tab / popup soft-locks host_hold, no menu | NEW | Nothing. demo.gd:586 FOCUS_OUT -> set_paused(true) -> net soft pause with no Esc menu. | this thread |
| 9 | 3-hour run: churn, marker_rows leak, `_process` craft guns | PARTLY | growcap_v70 (T2) caps 12 growers, sharecap/caps (R3_17) the host leaks; `marker_rows` (feel_hud.gd:356, hudimp.gd:94) is NOT capped. Pooling and gun stepping = architecture. | open: marker_rows cap is a small job |
| 10 | No native crash handler; relaunch wipes heartbeat.log | PARTLY | logkeep_v70 (v7a) keeps the last log as .prev; recutc_v70 stamps UTC; crashpeer_v70 (v5). Not covered: native SEH/minidump (PC/laptop build only), `cx << 32` signed-shift UB (reach_pairs.cpp:62/67), negative tick OOB (soldier_store.cpp:170), "nosha". | open: C++ UB part is small; minidump = PC |

## Notes for the other owners
- None of 3, 5, 6, 7, 9, 10 is already fixed: no owner needs to drop one. Item 4 should NOT be built (policy hold, PC C20).
- 6 overlaps friendline_v70 and 7 overlaps headclaim_v70: build on top of them, not beside them.
- 9's marker_rows is a growcap-style cap (one line + a row in growscan); 10's shift UB is a one-line cast in two places (needs a DLL rebuild).
