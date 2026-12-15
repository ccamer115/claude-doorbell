# V4: everything waiting on Costa, one table (15 Dec 08:45Z, cloud)

This page folds in the morning page (R2/COSTA_MORNING_1215.md), the M2 sheet, S8's prepared diffs and every handback that asks Costa something. Newest first. ★ marks our recommended answer. "Ready" means a diff is built, so a tap is enough. For prepared options, S8 (QUEUE_NEXT/S8/apply_option.sh) applies each pick.

**Clocks that set the cost of waiting:**
- The PC runs today at 13:00Z (8 am ET).
- V70 locks Thu 17 Dec.
- The LAN test is 19-20 Dec.
- The demo is Sat 26 Dec.

| # | asked | item | ★ recommended | ready? | cost of waiting | file |
|---|---|---|---|---|---|---|
| 1 | 08:45Z | Shadows a little dark: vibrancy pass (n43) | decide after the A/B stills | stills not made yet (refill 32 W8) | none yet | in/QUEUE_NEXT_REFILL32_PLAYTEST_2026-12-15_0845Z.md |
| 2 | 08:08Z | Soldier motion phase 2 (think, move, act batch in C++) is a deliberate fight-feel change | ★ not for the demo; phase 1 only | spec only | none. Phase 2 needs PC fight rows and golden re-records, which won't fit before 17 Dec anyway | S4_MOTIONPOSE/SPEC.md |
| 3 | 08:07Z | Storm-held waves: move them after the storm (built) or drop them | ★ move (as built) | built | none (it ships as move) | S6_STORMQUEUE/HANDBACK.md |
| 4 | 07:5xZ | O3 data clean-up, 3 lists: (a) 18 numbers in 2-3 files with different values, e.g. Sabre top speed 110 vs 500; (b) unused-file list; (c) 19 wave rows over the limit | ★ (a) one source per number; (b) approve the list, deletes only after your OK; (c) trim, or mark each "Costa OK" | lists ready | (c) the strict check stays red until you answer. (a) is a review-score point (area 4) | O3/TUNEDUP_LIST.md, O3/DEADSCOPE_LISTS.md, O3/HANDBACK.md |
| 5 | 07:33Z | Big text files in git (floor_kerel.json 29.7 MB, pelican77_skin.tscn 12.1 MB) to LFS | ★ yes, after the demo | n/a | none before 26 Dec | O5_FF3/HANDBACK.md |
| 6 | 07:33Z | First-time player picks (M4): fly-in skip / squad marker / fire-team price / 100k start points / tile art | ★ Hold Tab lands at the pad after 10 s (a teleport, not an assist); green ▼ + distance; one name, 1200; keep 100k; art thread makes the tile | **ready** (S8 m4_1b, m4_2b, m4_3a; gauges PASS with reds) | needs a PC boot_world check. Tap before 13:00Z and it rides today's PC run; after that it waits for the next run | Q3_M4ITEMS/COSTA_CALLS_M4.md, S8/README.md |
| 7 | 07:33Z | Wave rhythm (P7): A today / B rounds with short breathers / C every 0:45 | ★ B | **ready** (S8 p7_b; totals unchanged 141/166) | the wave_schedule golden must be re-recorded on the PC. Picking after today's run means a second re-record and a second ABAB frame row | P7/P7_WAVE_FEEL_TABLE.md |
| 8 | ~06:19Z | Put the build loop (tools\buildloop) into git (N17, your tools) | ★ yes, after the demo | n/a | one review point stays open (area 17 "build loop outside git") | O2/HANDBACK.md |
| 9 | ~06Z | A pilotless 26.5 m fall did 0 damage to the craft and riders | ★ count it as a crash | not built (a crash-manager change) | about half a day to build and gauge, so it must be picked by Wed to make the 17 Dec lock | M6_EXITPATHS/HANDBACK.md |
| 10 | ~06Z | Host-quit message vs auto-rejoin: retire one? | ★ keep both | done | **closed by itself**: byeonce_v70 (08:30Z) sends one goodbye; host quit is 705 ms -> 404 ms | V7E_QUITSTALL/ |
| 11 | 05:56Z / 05:34Z | Fold batches B02-B06 (always-ON switches folded into code) | ★ yes in stages: B02-B03 now, the demo path after 26 Dec | **prepared, not applied** (L1, M3, REBASE_40c89b29_C2O4 layer 2) | each day of waiting means another rebase onto the moving main (~1-2 h each). Areas 1, 2 and 16 of the review stay where they are | L1/README.md, M3/README.md |
| 12 | 05:35Z | Gemini review copy: with comments that cite earlier findings, or scrubbed | ★ scrubbed (b) | ready (L2 pin) | needed before the next review run only | L2/REVIEW_PIN_v7c.md |
| 13 | ~05Z | A joiner lands with the Esc menu open after the load screen | ★ straight into play | **ready** (S8 mp5_joinplay, gauge PASS 4/4, red fails) | needs a LAN pair row. If not picked before the 19-20 Dec LAN test, every friend's first frame is a menu | I5_JOINER60/HANDBACK.md |
| 14 | ~05Z | Aircraft guns fire at ~86% of their data rate (a shot waits for a whole 60 Hz step; rate 10 gives ~8.6/s, computed) | ★ keep as is (same at every frame rate) | nothing to build for keep | none. Full rate is a small data/code change if you want it | F7_MORNING_PACK/MORNING_PACK_2026-12-15.md section 3 |
| 15 | 04:59Z | K3 lists: dead files, 109 readers to move to the one switch reader, god-hook map | ★ approve the lists. Deletes and moves only after your OK, item by item | lists ready | review areas 1 and 16 (dead code) | K3/README.md |
| 16 | ~04:30Z | Moth hover nose-down (K6): A keep / B 37 deg nose stop / C slower pitch | ★ A until you fly row MOTH-HAND | card in the stall thread | none; it is a feel call for your flight | K6/NOTE_FOR_COSTA.md |
| 17 | 04:16Z (you said not yet at 23:20Z 14 Dec) | Delete the old Squad Return code (I7: 10 files, -249 lines; OFF today) | ★ approve | **ready** (on 11273cdc+v7b, needs a rebase) | its OFF row must be gone by 28 Dec (NO-OFF rule). It is dead code in the review (area 16) | I7_SQUADRETURN_DELETE/LIST.md |
| 18 | ~05Z | M2 sheet, 9 items | see the sheet. ★ yes on all: Drawbridge after your host check; Crossbow if the look passes; Squad Return = #17; expired switches: extend 79, fold 621, remove 58; fold in stages; sabotage switches dev-only; demo clean-up (J7 lists: user paths, root debris, version V70); retire 2 lab tests; fold batch B01 + drop 9 dead PLAY_SAFE lines | lists ready; B01 built (K5) | the expired-switch gate (J5) stays baseline-only. Drawbridge/Crossbow need your PC look pass **today by 14:00Z** or they slip to the next run | M2/COSTA_DECISIONS_M2.md |
| 19 | ~02Z | Storm feel: (1) push hover craft in the storm too? (2) wind sound: nothing on the approved list is wind | ★ (1) yes, at half strength; (2) keep the drone stand-in until you pick an approved file | (1) not built; (2) nothing | (1) about 2 h to build if yes | /mnt/project-files/COSTA_CALLS_1215/STORMFEEL/HANDBACK.md |
| 20 | 14 Dec 03Z | MON_1 backups delete list | ★ approve | list ready | disk and dead-code noise only | P8/STATUS_MON1-5.md (BACKUPS_FOR_COSTA_OK.tsv) |

## Not Costa's (so not in the table)
- **Soldier cap 200:** you already said "200 if the timing holds". It waits on the PC timing row C20 today, not on you. R6 says 200 costs about +28% sim time over 140 (cloud measured; the PC numbers are a guess).
- **Stall table:** answered at 01:52Z. The fold is in the stall thread.
- **Strike OFF in shipped bats:** the PC drops the REACH_STRIKE_V69=off line in the G22 cut (coordinator 07:46Z).

## Fastest path if you only have one minute
Tap "all ★" for rows 6, 7 and 13. They are built, gauged and ride today's 13:00Z PC run. Rows 11, 17 and 18 are the review-score ones.
