# Morning pack, Tue 15 Dec (for Costa and the Gemini review)
Written 00:15Z Tue 15 Dec (7:15 pm ET Mon) by Claude2. Fiction: a video game. One page; details are in the files named in brackets.

## 1. What landed overnight
- The PC is on **HEAD 11273cdc**. Every gate is green there.
- Order: fec5a422, then cdd5b0f4 (first review stack + fold batches 1-3), then e7219965, then 9eafa8af (stacks v3 + v4), then 11273cdc (stack v5 + rockvar ON + squadreturn OFF).
- **Stack v6** is cut on top of 11273cdc: REVIEW_STACK/v6/REVIEW_STACK_v6_on_11273cdc.diff (fce9b2ab), with PLAY_SAFE_11273cdc_v6.bat (a69934f9). It passes 21 gates and the 6 goldens are unchanged. It holds squadhold_v70, which replaces squadreturn (your 23:20Z call: if you die and your squad survives, it holds position and you get a "squad still alive" notice). It also holds the three deletes you OK'd at 23:52Z (squadwatch, the 76 .bak files, the 4 junk files), an error smoke test and the Drawbridge fan register entry.
- Every change ships ON. Each one has a gauge, a red control seen failing, and an off line in PLAY_SAFE (217 switches in the v5 bat).
- The six old space-game features are removed: flak, attack landing, fire lanes, flux charge, orbital slots and in-system jumps. Their code stays in fec5a422 and every older build.

## 2. What you'll notice ON in play
- **Guns:** the Warthog LRV chaingun fires on LMB (14 rounds/s). The Wolverine and the Rocket Warthog fire salvos. Gauss and Rhino have recoil.
- **LAN:** the joiner gets kill feed lines and points. The host checks every joiner claim (seats, hits, buys, respawns). Up to 6 friends join, plus the host.
- **World:** the new desert rocks are on (rockpal, rockrange, rockvar, ftkkit) and the Bastion can be driven on the Rim. Drawbridge intake fans are on. Riders in the Millipede only take hits that can see them.
- **Squads:** if you die and your squad survives, it holds position and you see "squad still alive" (squadhold_v70, v6).
- **AI:** difficulty and AI tells are on, and native sight is on. On the old DLL it quietly uses the same-answer script path.
- **Memory:** the long-night leak is fixed. It was the squad sighting queue, not the Beetles, and the PC verified it.

## 3. What the PC runs at 13:00Z (8 am ET)
- One command runs the list: `Q14R7/Y9/RUN_PC_ROWS.bat` (69 rows in Q14R7/X7/PC_ROWS_TUE_2026-12-15.md). Single rows: `python -I tools\v70\c1rows\c1rows.py <rows>`.
- **First:** goldens 6/6, rule gates, then the DLL check. Copy the reach_sight 1.2 and reach_soldier DLLs into bin\, then run `native_stamp.py stamp ... --add` once.
- **Logic rows:** AAR close, Bastion, respawn pair, Seraph landing, Pelican, Moth, stall rows and gear rows.
- **Timing (quiet PC):** AIBUDGET 100/200 soldiers, the brain-split A/B (`Q14R7/PCTIME/SPLITS_AB.bat`) and the 7-player A/B (`SEATCAP_AB.bat`).
- **Your eyes only:** the Crossbow, Drawbridge and Trebuchet look checks, and the gun binds feel.

## 4. Held, and why (QUEUE_NEXT/D7_HELD/WHAT_LANDS_WHEN.md)
| item | waits for |
|---|---|
| Crossbow, Drawbridge, Trebuchet FX merges | your look pass at the PC (today by 14:00Z). Pass = lands; Drawbridge/Treb fail = removed Wed |
| Movers, gear damage | the PC unit rows today. Fail = removed Wed |
| Storm spike fix (n18), pipeline warm (poolwarm) | laptop rows today |
| Pack signing pin | the first build that ships a signed bundle. Earlier would make the PC refuse its own build |
| Ballista FX | an art socket remap first |
| Deleting the old squadreturn code (it is OFF) | your OK, due by 28 Dec |

## 5. For the Gemini review
- Read `CRV17C/QUEUE_NEXT/R3_15/GEMINI_REVIEW_PACK_README_v3.md`. Section 8 maps all 19 areas from the last review to the proof in this build and lists what is still open.
- Still open:
  - a native crash dump (needs a Windows C++ build),
  - render hot-path timers (today's PC frame rows),
  - the build loop living outside git (PC).
