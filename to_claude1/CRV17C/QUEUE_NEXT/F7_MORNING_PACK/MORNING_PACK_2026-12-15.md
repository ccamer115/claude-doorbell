# Morning pack, Tue 15 Dec (for Costa and the Gemini review)
Refreshed 02:15Z Tue 15 Dec (9:15 pm ET Mon; v7a added) by Claude2. Fiction: a video game. One page; details are in the files named in brackets. Earlier 00:15Z copy: superseded_0015Z_MORNING_PACK.md.

## 1. What landed
- The PC is on **HEAD 11273cdc**. Order: fec5a422, cdd5b0f4, e7219965, 9eafa8af, 11273cdc.
- **Stack v6** on 11273cdc: REVIEW_STACK/v6/REVIEW_STACK_v6_on_11273cdc.diff (fce9b2ab), bat PLAY_SAFE_11273cdc_v6.bat (a69934f9). 21 gates green, 6 goldens unchanged. Holds squadhold_v70 (your 23:20Z call) and the three deletes you OK'd at 23:52Z.
- **Stack v7a** is cut on 11273cdc + v6 (REVIEW_STACK/v7/): v7a diff 5e59e755, combined on 11273cdc 212fba9d, bat PLAY_SAFE_11273cdc_v7.bat (8466d8ca). It holds every CRV-05 fix below plus wavemix and wavebudget, all ON; the 4 code deletes you OK'd are listed in STACK_ORDER_v7a.md. All gates green (GATES_v7a.md). v7b adds review fixes for lanpick, survceil and loadfinish.
- Every change ships ON with a gauge, a red seen failing, and an off line in PLAY_SAFE.

## 2. Overnight: the CRV-05 review fixes (all ON, each with gauge + red)
Ten top risks checked against what we already had (CRV05/DEDUP.md): 4 new, 6 only partly fixed.
| risk | fix (switch) | folder |
|---|---|---|
| 1 joins miss the host on a PC with a virtual network card | lanpick: listen on every card, join code prefers the real card | CRV05_R123 |
| 2 a full lobby skipped the soldier ceiling | survceil: ceiling checked on every launch | CRV05_R123 |
| 3 joiner loses a jump after a hitch | rxkeep: a dropped jump rides in the oldest kept input | CRV05_R123 |
| 4 an old update could hide a live vehicle | vehstale: older rows skipped whole | CRV05/C2_RISK4_RISK5 |
| 5 busy host stalls 16 ms, then uses old AI orders | brainmiss: wait 3 ms max, else soldiers keep their last order | CRV05/C2_RISK4_RISK5 |
| 6 loading screen lifts with work still running | loadfinish: warm-up continues in the background, LAN waits for it (v2 after review) | CRV05/R6_LOADFINISH |
| 8 endless waves want more craft than exist | poolclamp: want capped at the 10 built, logged | CRV05_R8R9 |
| 9 bomb sticks all drew the full blast effect | bombfx: counts impacts, not releases | CRV05_R8R9 |
| 10 replay check could pass falsely | replayctl: hashes the fight, not the seed line | in v7 (cab9f611) |
- **NEXT10** (CRV05/NEXT10_BUILD): 8 more fixes ON (vmapforget, logkeep, cmdtick, preloadfail, survctl, vrowsonce, riderhitphys, README/export text) plus **your OK'd deletes** (01:02Z): the impossible crawl branch in flight_plane.gd and the always-true gates early_on, stall_on and brains on(). vrowsonce cut host snapshot work 4.50 to 1.39 ms in the cloud (7 joiners, 40 vehicles).
- CI: `ci/verify.sh --v70` now runs 112 v68-v70 gauges, green 112/112 (F8_V70TIER).

## 3. Your answers tonight
- **01:02Z, soldier cap:** 200 if the timing holds. PC row **C20** tests 140 vs 200 with 7 full squads. Pass moves the cap to 200; until then it stays 140.
- **01:02Z, deletes:** done in NEXT10 (above).
- **01:03Z, pools:** keep 10 Dragonflies and 10 Beetles (poolclamp at 10).
- **01:03Z, wave variety:** **wavemix** is in v7a, ON: Bombardiers (the tank) plus Millipede and Cicada troop drops in endless waves, existing models only, inside the soldier ceiling. Needs one PC frame row.
- **01:41Z, wave governor:** **wavebudget** is ON in v7a (same wave on any PC).

## 4. What the PC runs at 13:00Z (8 am ET)
- One command: `Q14R7/Y9/RUN_PC_ROWS.bat` (now **95 rows**, PC_ROWS_TUE.ps1). Single rows: `python -I tools\v70\c1rows\c1rows.py <rows>`.
- **First:** goldens 6/6, gates, the DLL check (reach_sight 1.2 + `native_stamp.py stamp ... --add`), then `ci/verify.sh --v70`.
- **Timing (quiet PC):** AIBUDGET 100/200, SPLITS_AB, SEATCAP_AB, **C20 soldier cap 140 vs 200** (Q14R7/PCTIME/SOLDIERCAP_AB.bat), brainmiss on/off at 200 soldiers, vrowsonce host frame in a 7-seat game, wavemix ramp, the wavebudget PC budget.
- **Your eyes only:** Crossbow, Drawbridge, Trebuchet look checks and the gun binds feel.

## 5. Held, and why (QUEUE_NEXT/D7_HELD/WHAT_LANDS_WHEN.md)
| item | waits for |
|---|---|
| Soldier cap 200 | PC row C20 |
| Crossbow, Drawbridge, Trebuchet FX | your look pass at the PC (today by 14:00Z) |
| Movers, gear damage | PC unit rows today; fail = removed Wed |
| Storm spike fix (n18), poolwarm | laptop rows today |
| Pack signing pin | first build that ships a signed bundle |
| Ballista FX | an art socket remap first |
| Old squadreturn code (OFF, still in the tree) | removal by 28 Dec, needs your OK |

## 6. For the Gemini review
- Read `CRV17C/QUEUE_NEXT/R3_15/GEMINI_REVIEW_PACK_README_v3.md` (section 8 maps the last review's 19 areas to proof). CRV-05 risk map: CRV05/DEDUP.md.
- Still open: a native crash dump (Windows C++ build), render hot-path timers (today's PC rows), the build loop outside git (PC).
