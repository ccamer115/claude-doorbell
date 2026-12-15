# G22 manifest (Y1, refill 34). One page. Claude2 cloud, 15 Dec ~09:45Z. Fiction: a video game.
Detail per row: QUEUE_NEXT/R5/G22_PASS_CRITERIA.md (rows 0-23) + REVIEW_STACK/v7e/STACK_ORDER_v7e.md ("PC rows owed"). This page only orders and assigns.
Time estimates are GUESSES (from each row's own run length + load), not PC measurements.

## 1. What ships
- **Tree:** PC main 40c89b29 + REVIEW_STACK v7d (76c7ad88) + v7e (REVIEW_STACK_v7e_on_v7d.diff). Checked here: it applies clean on v7d (commit 9c3999a8 in /root/w/y1).
- **Switches:** 1,092 registered; 332 v70, of which 326 are ON in data.
  - The 6 v70 OFF ones each have a written reason in data/v70/off_reasons.json: buyold, n18, packsign, poolwarm, rockfar, squadreturn. squadreturn is OFF until its REMOVE by 28 Dec, which needs Costa's OK.
  - The full list is docs/v70_switches.md in the tree (a generated file). The PC row per switch is docs/v70_pc_rows.tsv (333 lines).
- **Physics:** Jolt is the default. Godot Physics is the fallback, decided by row 9.
- **Soldier cap:** stays 140. 200 only after a C20 PASS plus a separate -Apply run (row 12).
- **Bats:**
  - PLAY.bat: everything ON.
  - PLAY_SAFE_40c89b29_v7e.bat: 569 `set "REACH_..._V70=off"` lines, so every new switch is off.
  - lan/SAFE_HOST.bat + lan/SAFE_JOIN.bat: the same off set, with the LAN core (SURVNET_V68, VEHNET_V67) kept on.
- **Not in G22 (waits):** v7f queue (REVIEW_STACK/v7f_QUEUE.md, 16 entries), fold batches B01-B06 (Costa), S5 firstspread (QUEUE_NEXT/S5, next cut).

## 2. PC row order (quiet PC, Jolt default, one Godot at a time)
| # | Row (criteria row) | Why here | Time (GUESS) |
|---|---|---|---|
| 1 | 0 DLL stamp | every native row is void until GREEN | 2 min |
| 2 | v7e C27 tunebake write + commit 2 data files | changes data used by later rows | 5 min |
| 3 | 15 Golden 6/6 (+ v7e datalits: values equal the old literals) | gameplay-change stop sign, first | 10 min |
| 4 | 14 Full v70 tier with real art | catches the 14 cloud-blind rows | 30 min |
| 5 | 3 + 4 crash guards | blind-on-crash risk | 5 min |
| 6 | 1, 2, 5, 16, 17 short gauges | cheap PASS/red pairs | 15 min |
| 7 | 9 JOLT71 | decides the physics default before any frame row | 20 min |
| 8 | v7e C-SYSTICK A/B + AIBUDGET 100 | ON mean <= OFF +2 % | 10 min |
| 9 | 8 flyinfog, 10 wavemix, 11 wavevar, 12 C20 | frame bars (p95 <= 16.7 ms, draws <= 1,000) | 75 min |
| 10 | 6 Gemini 3/5, 7 Bastion | long survival rows | 20 min |
| 11 | 13 H4 flight feel (59) | long; reruns allowed per row | 30 min |
| 12 | By eye: 18 firsthelp, 22 savehard, v7e seathelp, W4 pad look, 23 envgate on the exported exe | needs a person at the screen | 20 min |
| 13 | v7e stormspace: one survival run past 15:25 | one long run | 17 min |
| 14 | Two machines: 19 ghost shells, 21 exit paths, v7e vehhitauth, 20 netinterest soak, N4 rehearsal with lan/SAFE_HOST + SAFE_JOIN (Y4 fallback row) | needs the laptop joiner | 45 min |
| | **Total** | | **~5.5 h** (one PC; rows 12-14 can overlap with a person present) |

## 3. Rollback plan
- **One row fails:** set only that row's "Flip OFF first" line (criteria doc) in PLAY.bat and rerun only that row. If it passes, ship with that one line, and write it in the G22 notes with the row log.
- **The game misbehaves on the night (single player):** run PLAY_SAFE_40c89b29_v7e.bat. It is the same build with every new switch off.
- **A friend's join fails on the full bats:** host AND all joiners switch together to lan/SAFE_HOST.bat + lan/SAFE_JOIN.bat.
  - Never mix SAFE_JOIN with a full host. The same switches on both ends is what the LAN core expects.
  - Y4 proves this fallback end to end (one switch broken on the joiner: full bat fails, SAFE pair joins).
- **Still failing on SAFE:** the problem is not a v70 switch. Send safe_host.log + the joiner's log; no more flips that night.
- **Golden moves without a switch that explains it:** STOP the cut (row 15). Re-record a golden only with a written reason.

## 4. Who decides each flip (★ = proposed, Costa to confirm)
| Decision | Who |
|---|---|
| A "Flip OFF first" line after a row FAIL (mechanical, per the criteria doc) | ★ the PC thread running the rows: flip, rerun, report in the ring |
| Jolt vs Godot Physics default (row 9 C over 5 %) | Costa (feel change) |
| Soldier cap 200 `-Apply` (row 12 PASS) | Costa |
| A golden re-record, any delete or REMOVE (squadreturn, delete lists) | Costa (rule: no deletes without his OK) |
| Ship G22 / switch to SAFE bats on demo night | Costa (on the night: whoever is hosting may switch to the SAFE pair at once and tell him after) |
| Cutting the bats (PLAY_SAFE, SAFE_HOST/JOIN) | the stack thread (lansafe.py / batenv.py write; never edit a shipped bat in place) |
