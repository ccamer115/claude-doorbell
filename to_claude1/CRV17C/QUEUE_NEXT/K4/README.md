# K4: one unattended PC run for v7c (REFILL 21, Claude2 cloud, 15 Dec 2026)

`PC_RUN_V7C.bat <Godot 4.7.2 console exe> [FROM]` from the game tree root. The tree is PC main 11273cdc + REVIEW_STACK_v6v7c_on_11273cdc.diff (a9510084).
- Swap in the crashtrail + joinerai DLL set (CRV05_GEMINI/I10_CRASHTRAIL/dll_with_I6_joinerai/) into bin\ BEFORE running.
- Put the Bastion R6 art at assets\v70\bastion_r6\Bastion_LOD0.glb (sha ba10d715).
- Copy this whole K4 folder anywhere. The master finds its row files in rows\ next to it.
Results go to logs_v7c_run\<stamp>\SUMMARY.txt (one line per step: exit code, start, end) plus each row's own log folder. Send all of them back.
FROM resumes at a step number after a stop. Nothing applies the 200 soldier cap: C20 runs without -Apply.
Written in the cloud; the .bat itself was NOT run on Windows (no Windows here). If a step line misparses, run that row's own .bat by hand. Each one is listed below.

## Order (cheapest first). Times are GUESSES from the owners' headers, not measured on the PC. Total about 2.5-3 h.
| # | step | row file | est. time | expected (PASS) | owner |
|---|------|----------|-----------|-----------------|-------|
| 0 | DLL check | tools\v70\nativestamp | s | NATIVESTAMP RESULT GREEN. RED = the DLL swap was not done, so every native row is void | I10 |
| 1 | bgnodraw | rows\PC_ROW_BGNODRAW.bat | ~1 min | BGNODRAW PASS (ND1-3); -- off FAIL ND1 ND2; LOADFINISH RESULT PASS (read the lines; the bat exits 0) | LOADFINISH_NODRAW |
| 2 | survceilfloor | rows\PC_ROW_SURVCEILFLOOR.bat | ~1 min | SURVCEILFLOOR PASS SF1-6; off FAIL SF1 SF2 SF4; SURVADMIT RESULT PASS (read the lines) | SURVCEIL_FLOOR |
| 3 | CT3 crash guard | tests/v70crashtrail/run.sh (Git Bash) | ~2 min | CRASHTRAIL GAUGE: PASS, exit 0; FAULTW/FAULTM rows show code=0xc0000005 + a .dmp | I10 |
| 4 | CT2 Windows guard | tests/v70crashtrail/win_guard.sh arm + rows\win_fault.exe | ~1 min | WINGUARD: PASS (arm), exit 0 | I10 |
| 5 | gearspawn | tests\v70gearspawn\PC_ROW_GEARSPAWN.bat | ~3 min | free pads PASS, blocked pads PASS, "RED OK"; "no level free spot" = send the log | LANCE_FIX |
| 6 | Gemini 3/5 | rows\PC_ROW_GEMINI_3_5.bat | ~5-8 min | BOMBROOF RESULT: PASS + RED OK, SPLASHSTARVE RESULT: PASS + RED OK, SURV-PEAK: PASS with no SCRIPT ERROR | GEMINI_3_5 |
| 7 | Bastion | tests\v70bastseat\PC_BASTION_ROWS.bat | ~8-12 min | G1-G4 ON exit 0, reds exit 1; R1 R6-FLOOR (cloud FAIL 5,255/13,661 points over 2 cm; report); B1-B3 RESULT lines; F1 ABAB 60 s frame numbers (report); X1 exit 0 = clean shutdown. Logs logs\BASTION_PC\ | BASTION |
| 8 | C22 flyinfog | rows\FLYINFOG_AB.bat (2 rounds) | ~10-15 min | ON p95 <= 16.7 ms; ON median <= OFF +5 %; draws <= 1000 (chunk draws up to ~394); memory <= OFF +64 MB | FLYINFOG |
| 9 | JOLT71 (7.1) | tests\v70joltbody\PC_ROW_JOLT71.bat | ~15-20 min | A JOLTBODY: PASS (JB-COST may SKIP if the tick is over 2 ms), red FAIL JB-STATIC; B GOLDENENGINE: PASS, red FAIL GE-JOLT,GE-SPLIT; C Jolt ON frame mean <= 1.05 x Godot (7.1 had 3.56 vs 2.88 ms); D goldens 6/6 | JOLT71 |
| 10 | wavemix | tests\v70wavemix\PC_ROW_WAVEMIX.bat (N 6, 180 s, ABAB) | ~15-20 min | ON p95 <= 16.67 ms and draws <= 1,000; ON-OFF p95 and memory deltas are for Costa. logs\WAVEMIX_ROW\SUMMARY.txt | WAVEMIX |
| 11 | wavevar | rows\PC_ROW_WAVEVAR.bat (540 s per arm) | ~20-25 min | gauge 6 rows PASS, -- off FAIL; ON WAVEVAR lines at 9:00 12:00 13:30 15:00 17:00, OFF none; ON p95 <= 16.67 ms, draws <= 1,000 | H1_WAVEVAR |
| 12 | C20 v2 | rows\C20_SOLDIERCAP_V2.bat (3 rounds, NO -Apply) | ~20-30 min | PASS: at n=200 frame_mean <= 8.33 ms AND p95 <= 16.7 ms. FAIL keeps 140. Unlocking 200 is a separate -Apply run | I1 |
| 13 | H4 flight feel | rows\RUN_FLIGHTFEEL.bat (59 rows) | ~25-40 min | exit 0 = no FAIL/TIMEOUT; logs_flightfeel\<stamp>\results.json; 2 rows are by hand (see H4 README) | H4 |

C20: this run uses I1's C20_SOLDIERCAP_V2. It replaces GEMINI4/SOLDIERCAP_AB.bat and Q14R7 SOLDIERCAP_AB.bat, because drawadmit_v70 (in v7c) locks the ceiling and only V2's -Apply unlocks it.

## Not in this run (need a person, two machines, or the cut)
- Costa plays: cockpitaim (hover, cockpit view V, W onto a target, LMB; real D77/E2 art); C20b 5-min Firebase crowd look; C25 perfmon look (host + 1 joiner); bgnodraw slow-PC look; Bastion feel.
- Two machines on LAN: G8-PC focusmenu Alt-Tab, G1-PC / P-CS crewseat both ways, G2-PC pilotlost + deathsync, hostgone, peerkey/linkrefuse/autorejoin, lanonecard bind (flag: the J3 owner disputes bind-one-card), joinerai + proxyrig host/joiner frame rows, wavevar LAN pair.
- Cut steps: CT4 `python -I tools/v70/crashtrail/stamp_build.py .` before export; reach_soldier DLL rebuild if the PC builds its own (then restamp NATIVE_STAMP).
- Owed v7a/v7b rows that already have their own runners: see STACK_ORDER_v7b.md (C21 wavebudget, vrowsonce, riderhitphys, drbfan, engoff, stallreview/stormfeel fly rows, boot_world re-record).
- longrun's 4 rows and fixedgun's rows have no runner file; they are in CRV05_GEMINI/09_LONGRUN and 09_FIXEDGUN HANDBACK.md (soak.sh needs Git Bash, ~15 min). Add them by hand if time allows.
