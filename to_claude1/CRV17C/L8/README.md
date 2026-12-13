# CRV17C L8: Step 6f rebased onto v3 + main 895bbfae (prep only; NOT landed, waits for the PM's go)

Base commit (local) 632d22b4 = 8d973774 + MAIN_895bbfae (cca4188e) + I5 STACK_all_v3 (61f92b37), applied clean.
On top: the 10 6f commits from branch monday-6f-b0b (built on b0b31650), cherry-picked in order, + 1 L8 fix.
- patches/0001-0011 (git format-patch, `git am` on a tree at the base above), or one diff: 6f_on_v3_main895bbfae.diff.
- l8-6f.bundle needs the local base commit; use the patches or the diff instead.

## Conflicts (4, all resolved by hand; everything else merged clean)
1. 6f-4, fps/actors/dropship/controller.gd v58_crash_tick: main's GROUNDHIT (soft hit share, crawl_on_hit) vs 6f's "AirDmg is the one hull pool".
   Kept both: GROUNDHIT's soft branch and crawl rule unchanged; with AirDmg on, hull_hp now only mirrors AirDmg (also after the soft hit, a 3-line addition so the HUD matches); with AirDmg off, the old hull_hp path and blow-up stay.
2. 6f-4, fps/v68/survnet/survnet.gd _host_airhit: E2's class caps (airhit_cap/hull_reach) vs 6f's joiner-pilot collision claim. Collision claims go first, unclipped (6f); other classes use E2's cap.
3. 6f-6, fps/v58/crew_v58.gd _splash: SHELLAIR's `"shell": true` VehDmg.splash line + 6f's Damage.splash for LAN joiners. Both kept.
4. 6f-7b, survnet.gd _host_airhit: Damage.seat_caps (Cobra 450) now takes E2's class cap as its default (was the flat 200). So a Cobra seat still gets max(class cap, 450).
5. (not a text conflict) 6f-8's R_ONE_DAMAGE flagged 1 new write: main's GROUNDHIT `hull_hp -= hp_max*soft` on the AirDmg-off path. Commit 0011 raises the controller.gd baseline 1 -> 2 with a note (same kind as the counted legacy write).

## Checks run here (cloud, Linux headless; stand-ins as L3)
| check | result |
|---|---|
| opclash (I4) | PASS: wire ids 34, surv ops 14 (OP_UPLINK 13, OP_STRIKE 14, 12 = OP_REQSPAWN). Red: OP_STRIKE set to 13 -> "DUP surv 13" seen |
| R_ONE_DAMAGE | PASS 27 writes, 0 new; --selftest PASS (planted write FAILs) |
| parse, 33 changed .gd files | 0 bad |
| RG5 gauges 05, 07, 10a, 08, 10b, 06, 0123, 0409, 06c | all 9 PASS; 06c red REACH_SURVNET_CONTROL=localbomb FAIL (as it must) |
| damage_table | == v3 ON, == PC golden (exact) |
| soldier_trace | == v3 ON (303 bolts / 260 hits / 10 kills; farhitnow ON, see L3) |
| hit_table | 6f tree == same tree at the base commit (6f changes nothing). This tree's stand-ins put soldiers at y -50.0 vs -54.6 in ~/v3 (setup, not code) |
| stacks after 6f | N1b applies clean on top; S5 craftgate applies clean after N1b; I3 envgate clean |

## Rows still owed (not runnable in the cloud, or need real LAN)
- soldier_trace on the PC: re-record with v3 ON (farhitnow_v70 changes it, not 6f) and check 6f == v3 there.
- hit_table golden on the PC (real ground + bodies).
- flight_tape: does not run in the cloud on v3 or on 6f (Pelican D77 skin texture missing: pelican77_skin.tscn). 6f-4 touches the dropship crash path, so this is owed on the PC/laptop.
- NET-SURV-BOMB survival LAN pair (tests/v68_survnet/surv_pair.gd): PASS, and FAIL with REACH_SURVNET_CONTROL=localbomb (survival pair, laptop/PC).
- Joiner strike + Cobra check on a real LAN pair (RG5-4/RG5-9 ran on the gauge, with real packets through _on_packet).
- net_core pair (hangar row): NET-HIT 8 real claims applied, planted claim refused (it ran in the cloud before the rebase; not rerun here).
