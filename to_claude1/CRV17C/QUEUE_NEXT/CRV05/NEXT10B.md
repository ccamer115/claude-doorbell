# CRV-05 NEXT10B: 10 more fixes by points per effort (weakest areas), after DEDUP.md and NEXT10.md
Stamp 2026-12-15 ~01:35Z, Claude2 cloud thread "Harden LAN against join spam and replays". Base read: 11273cdc + REVIEW_STACK v6 (cloud tree /home/user/w/c5).
Source: CRV-05_REVIEW.md section rows for areas 16 Dead code (4), 2 Code craft, 5 Full game, 9 Correctness, 10 Determinism (5 each).
Skipped: everything in DEDUP.md (risks 1-10) and NEXT10.md (items 1-10 and its "Later" list: world.gd:550 split, floorwalk.gd:906, vehnet.gd:418,
world.gd:1064, terrain_view.gd:238), plus surv.gd _cycle (DEDUP #7/#8 own it; a split now would collide).
Effort: XS <30 min, S ~1 h, M 2-3 h, L more. Points = the CRV-05 area rows it answers (guess, no re-score yet).

| # | Fix | Where (11273cdc) | Area(s) | Effort | Switch / red plan | Build |
|---|-----|------------------|---------|--------|-------------------|-------|
| 1 | Tactical-map contacts step on render time (`clock += dt` in _process): the contacts book, its last-seen ages and the heat map change with frame rate. Step them on the physics tick count instead. | fps/v66/desert/tacmap3d.gd:849 | Determinism 5 (World) | XS | contacttick_v70; red = same 600 physics ticks at 30 vs 144 render fps give different step counts | BUILT (G5_NEXT10B_TOP3/) |
| 2 | Vehicle tick mixes seat role, drive and firing in one 80-line function: split into _tick_crew / _tick_drive / _tick_guns, same order, no behaviour change. | fps/v58/vehicle_v58.gd:546 | Code craft 5 (Vehicles + master) | S | refactor (no switch, U5 rule): u5scan SPLIT_MAX row (red = the unsplit function), goldens 6/6 SAME | BUILT (G5_NEXT10B_TOP3/) |
| 3 | Brain near-enemy scan is O(n^2) per active soldier (every worker walks the whole population). Per-tick team grid in the snapshot, ring search until K_NEAR is proven; same answers (ids, order, tie flag). | native/reach_soldier/src/brain_core.cpp:123-140 | Full game 5 (Brain + master), Perf 6 | M-L (C++, Windows DLL rebuild owed) | brainscan_v70 (env read in brains.gd, passed to the pool); red = answer diff vs the old scan; gauge = 200/400 soldiers identical + timing | BUILT (G5_NEXT10B_TOP3/; release DLL owed) |
| 4 | Host captures every soldier for every peer (no interest filter): per-peer radius tiers (near full rate, far 1/4, beyond 1.5 km only spawn/death). | fps/v67/net/world.gd:707 | Full game 5 (Net) | M | netinterest_v70; red = bytes/peer with 7 dispersed peers; PC LAN row | CLOSED 15 Dec 02:12Z: measured, no win (NB4_NETINTEREST/HANDBACK.md) |
| 5 | Dispersed players widen the near set (desfar near tier uses the union of all players): cap near-tier soldiers per player and spread the rest to the mid tier. | fps/v66/desert/desfar.gd:52, fps/v66/crowd/crowd.gd:343 | Full game 5 (Bodies, World) | M | nearbudget_v70; red = 7 players 1 km apart: near count > cap; PC frame row | BUILT (NB5_NEARBUDGET/, PC frame row owed) |
| 6 | Soldier brain mixes crew policy (seat choice, boarding) with combat behaviour: move crew policy into its own module called from the same two places. | fps/merge02/brain.gd:15, :153 | Code craft 6 (Brain) | M | refactor + u5scan row; golden soldier_trace SAME | later |
| 7 | Tactical map does classification, scene scan and drawing in one class: split the classify/scan into a model file. | fps/v66/desert/tacmap3d.gd:695, :810 | Code craft 5 (World) | M | refactor + u5scan row; tacmap probes | later |
| 8 | Vehicle motion reads scene collision results mid-step (flight_plane.gd:210): record them per physics tick before the integrator so replay can feed them. | fps/vehicles/flight_plane.gd:210 | Determinism 5 (Vehicles) | M | flightrays_v70; red = flight_tape differs when the ray order changes | BUILT (NB8_FLIGHTRAYS/, fixed contact order; PC flight_tape row owed) |
| 9 | Brain pool start has two gates (on() always true at :54, a6fix block at :100): one gate, named, logged. | fps/v66/brains/brains.gd:100 | Dead code 5 (Brain) | XS | folds into NEXT10 #2 (permanent-true gates) | give to NEXT10 #2 owner |
| 10 | Survival cycle selection (quota, governor, stats, log) in one 59-line function: split once DEDUP #7/#8 land. | fps/v67/survival/surv.gd:604 | Code craft 6 (Combat) | S | refactor + u5scan row; golden wave_schedule SAME | after DEDUP #7/#8 |

Order to build: 1, 2, 3, then 4/5 need PC rows, 6/7/10 are refactors after the stack settles.


Built 01:50Z 15 Dec: #1-#3 in G5_NEXT10B_TOP3/ (diff 7845a5ac on 11273cdc+v6, HANDBACK.md).
