# Morning pack, Tue 15 Dec (for Costa and the Gemini review)
Refreshed 05:30Z Tue 15 Dec (12:30 am ET; v7c added) by Claude2. Fiction: a video game. One page; details are in the files named in brackets. Earlier 00:15Z copy: superseded_0015Z_MORNING_PACK.md.

## 1. What landed
- The PC is on **HEAD 11273cdc**. Order: fec5a422, cdd5b0f4, e7219965, 9eafa8af, 11273cdc.
- **Stack v6** on 11273cdc: REVIEW_STACK/v6/REVIEW_STACK_v6_on_11273cdc.diff (fce9b2ab), bat PLAY_SAFE_11273cdc_v6.bat (a69934f9). 21 gates green, 6 goldens unchanged. Holds squadhold_v70 (your 23:20Z call) and the three deletes you OK'd at 23:52Z.
- **Stack v7c** is the latest cut (REVIEW_STACK/v7/): v7c diff f7195b1b on v7b, combined v6+v7c a9510084 on plain 11273cdc, bat PLAY_SAFE_11273cdc_v7c.bat (0dc2c56b). v7c adds 29 ON switches, including every Gemini fix listed below (crashtrail, joinerai, proxyrig, longrun, fixedgun) plus wavevar, lanonecard, hostgone, autorejoin, the Bastion set and perf guards. PC rows: STACK_ORDER_v7c.md. Earlier: v7b fb6a54a3 (bat 36214d2c), v7a 5e59e755 (CRV-05 fixes, wavemix, wavebudget; the 4 code deletes you OK'd are in STACK_ORDER_v7a.md).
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

## 3. Overnight: the second review (Gemini CRV-05, scored 77/190), all ON with gauge + red
Its top 10 were checked against our work (CRV05_GEMINI/DEDUP.md): none was already fixed. Item 4 (soldier cap 200) is held for the PC timing row C20. All other nine are built.
| item | fix (switch) | where |
|---|---|---|
| 1 only one human per ground vehicle | crewseat: gunner and passenger seats for joiners | v7b |
| 2 pilot leaves mid-flight, riders trapped | pilotlost | v7b |
| 3 bombs fall through roofs and bridges | bombroof | v7b |
| 5 blasts near dense walls do no splash | splashstarve | v7b |
| 6 joiners left out of the AI (friendly fire, ignored in vehicles) | joinerai | v7c |
| 7 joiner hit boxes frozen past 60 m | proxyrig | v7c |
| 8 Alt-Tab soft-locks the host | focusmenu: losing focus opens the Esc menu | v7b |
| 9 three-hour run slows down (churn, a marker list that grows) | longrun: host FX node churn -88%, new materials -92% (15-min cloud soak), marker list capped; fixedgun: aircraft gun rounds land on the fixed step, same at any frame rate | v7c |
| 10 no native crash handler, relaunch wipes the log | crashtrail: crash file + minidump, died logs kept, C++ bound fixes | v7c |
- **Your call (fixedgun):** aircraft guns fire slower than their data says, because a shot waits for a whole 60 Hz step. Rate 10 gives about 8.6 rounds/s, 8 gives 7.5, 6 gives 5.5 (computed from the code, not measured). Same at every frame rate. Left as is: say if guns should fire at their full data rate.
- The PC swaps in the crashtrail + joinerai reach_soldier DLL set (I10_CRASHTRAIL/dll_with_I6_joinerai) before any native row.

## 4. Your answers tonight
- **01:02Z, soldier cap:** 200 if the timing holds. PC row **C20** tests 140 vs 200 with 7 full squads. Pass moves the cap to 200; until then it stays 140.
- **01:02Z, deletes:** done in NEXT10 (above).
- **01:03Z, pools:** keep 10 Dragonflies and 10 Beetles (poolclamp at 10).
- **01:03Z, wave variety:** **wavemix** is in v7a, ON: Bombardiers (the tank) plus Millipede and Cicada troop drops in endless waves, existing models only, inside the soldier ceiling. Needs one PC frame row.
- **01:41Z, wave governor:** **wavebudget** is ON in v7a (same wave on any PC).

## 5. What the PC runs at 13:00Z (8 am ET)
- One command: `Q14R7/Y9/RUN_PC_ROWS.bat` (now **95 rows**, PC_ROWS_TUE.ps1). Single rows: `python -I tools\v70\c1rows\c1rows.py <rows>`.
- **First:** goldens 6/6, gates, the DLL swap and check (reach_sight 1.2, the crashtrail + joinerai reach_soldier set from I10_CRASHTRAIL/dll_with_I6_joinerai, `native_stamp.py check .`), then `ci/verify.sh --v70`.
- **Gemini rows:** bombroof, splashstarve, focusmenu (Alt-Tab in a LAN game), crewseat, pilotlost (STACK_ORDER_v7b.md) crashtrail CT1-CT4 (I10_CRASHTRAIL/HANDBACK.md: the Windows minidump check), longrun (look row, 30-60 min churn row, boot_world re-record) and fixedgun (Falcon/Trebuchet feel at 144 Hz and 30 fps).
- **Timing (quiet PC):** AIBUDGET 100/200, SPLITS_AB, SEATCAP_AB, **C20 soldier cap 140 vs 200** (Q14R7/PCTIME/SOLDIERCAP_AB.bat), brainmiss on/off at 200 soldiers, vrowsonce host frame in a 7-seat game, wavemix ramp, the wavebudget PC budget.
- **Your eyes only:** Crossbow, Drawbridge, Trebuchet look checks and the gun binds feel.

## 6. Held, and why (QUEUE_NEXT/D7_HELD/WHAT_LANDS_WHEN.md)
| item | waits for |
|---|---|
| Soldier cap 200 | PC row C20 |
| Aircraft gun rate (fixedgun) | your call: keep about 86% of data rate, or fire at the full rate |
| Crossbow, Drawbridge, Trebuchet FX | your look pass at the PC (today by 14:00Z) |
| Movers, gear damage | PC unit rows today; fail = removed Wed |
| Storm spike fix (n18), poolwarm | laptop rows today |
| Pack signing pin | first build that ships a signed bundle |
| Ballista FX | an art socket remap first |
| Old squadreturn code (OFF, still in the tree) | removal by 28 Dec, needs your OK |

## 7. For the Gemini review
- Read `CRV17C/QUEUE_NEXT/R3_15/GEMINI_REVIEW_PACK_README_v3.md` (section 8 maps the last review's 19 areas to proof). CRV-05 risk maps: CRV05/DEDUP.md (first review) and CRV05_GEMINI/DEDUP.md (Gemini's).
- Still open: the Windows minidump is built (crashtrail) but only proven on the PC (row CT2/CT3), render hot-path timers (today's PC rows), the build loop outside git (PC).
