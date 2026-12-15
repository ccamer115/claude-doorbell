# G22 PC runner order (AA8, refill 35). Claude2 cloud, 15 Dec ~10:05Z. Fiction: a video game.
One ordered list of every owed PC row, so the PC can run the unattended part alone and stop on the first real fail.
Pass rules per row: R5/G22_PASS_CRITERIA.md (rows 0-26). Order and rollback: Y1/G22_MANIFEST.md. This page adds the rows written after those two
(MF1-MF3, CS1-CS2, CP1-CP3, AIBUDGET-200, SYSTICK, C27, C29, C30, C-COLD, W7, W8-1, SN1-SN4, Y4, AA1) and puts everything in one order.
**Minutes are GUESSES** (each row's own run length plus load), not PC measurements.

## Tree
- G22 tree = 40c89b29 + v7d + v7e + **v7f** (REVIEW_STACK/v7f_QUEUE.md carries motionfuse, crashsym, tac3d, contactcap, W9 killwarm + C29/C30 rows, X4).
- Not in the v7f queue yet: Z_DRAWPASS crowdpass (crowdpass_on_40c89b29_v7d.diff, rows CP1-CP3 and the AIBUDGET-200 profile rig) and AA2 (tests only).
  Without them the runner SKIPS A14 and A20 and says so. Add them to v7f, or apply them on the PC tree first.
- Kit = a copy of CRV17C/QUEUE_NEXT (it needs K4/rows, S4_MOTIONPOSE/dll, S4_MF_PCROWS, I4_TRANSPORT_SHELL, J8_SURVCAP, AA1).

## Stop-on-first-fail rule
1. **GATE** rows print PASS/FAIL text. The first GATE fail **stops the run**. SUMMARY.txt names the row, its "Flip OFF first" line from R5 and how to resume.
2. **READ** rows are timed or diagnostic. They never stop the run on their numbers, because a frame miss is a flip decision, not a broken build.
   They are judged afterwards against R5. A READ row stops the run only when it printed **none of its result lines**: the game did not boot, or it crashed.
3. **DLL** (CS1): a failed symbols build does not stop the run. The S4 cloud DLLs go into bin\ instead, and SUMMARY says "NO SYMBOLS" for this cut.
4. After a stop: read the row log, set its flip line, rerun **only** that row (`-Only Axx`). If it passes, resume with `-From <next id>`, and the flip ships in PLAY_SAFE (R5 rule).
   If it still fails, the cause is elsewhere: send the log and ship nothing new.
5. A golden move (A04, or the golden inside A16) is never flipped by the runner. STOP the cut and send the diff (Y1 rollback).

## Block A: unattended (`G22_RUN.bat <godot console exe> <kit>`, quiet PC, one Godot)
| Id | Row | Class | Min | PASS (short; R5 for the full rule) | Flip OFF first |
|---|---|---|---|---|---|
| A01 | CS1 reach_soldier 0.6 build with PDBs, stamp `--builder pc` | DLL | 5 | CPPBUILD: PASS | none (S4 DLLs used) |
| A02 | Row 0 NATIVESTAMP check | GATE | 2 | NATIVESTAMP RESULT GREEN | none: restamp; native rows void until GREEN |
| A03 | C27 tunebake write + check (commit the 2 data files by hand afterwards) | GATE | 5 | TUNEBAKE RESULT GREEN | REACH_TUNEBAKE_V70=off |
| A04 | Row 15 golden 6/6 (+ v7e datalits: every value equals the old literal) | GATE | 10 | 6 lines `[x] PASS` | none: STOP the cut |
| A05 | Row 14 full v70 tier with real art | GATE | 30 | V70TIER RESULT GREEN | the failing row's switch |
| A06 | Row 3 CT3 crash trail | GATE | 3 | CRASHTRAIL GAUGE: PASS | only if the guard crashes the game |
| A07 | Row 4 CT2 Windows guard | GATE | 2 | WINGUARD: PASS (arm) | as A06 |
| A08 | CS2 crash read-back (crashsym) | GATE | 3 | CRASHSYM-ROW DMP PASS + TXT PASS | none: send the log |
| A09 | Row 1 bgnodraw | GATE | 1 | BGNODRAW PASS, off FAIL, LOADFINISH RESULT PASS | REACH_BGNODRAW_V70=off |
| A10 | Row 2 survceilfloor | GATE | 1 | SURVCEILFLOOR PASS, off FAIL, SURVADMIT RESULT PASS | REACH_SURVCEILFLOOR_V70=off |
| A11 | Row 5 gearspawn | READ | 3 | free + blocked pads PASS, RED OK | REACH_GEARSPAWN_V70=off |
| A12 | Row 16 I4 dropoff + shellfeel | READ | 5 | the row's own PASS lines | REACH_DROPOFF_V70, then REACH_SHELLFEEL_V70 |
| A13 | Row 17 survcapdata | READ | 2 | row PASS | REACH_SURVCAPDATA_V70=off |
| A14 | CP1 + CP3 crowdpass gauge | GATE | 4 | DRAWPASS GAUGE GREEN | REACH_CROWDPASS_V70=off |
| A15 | SYSTICK order, fight arm + red move | GATE | 3 | SYSTICK PASS fight; red SYSTICK FAIL fight | REACH_SYSTICK_V70=off |
| A16 | MF1-MF3 motionfuse (DLL copy + stamp, equality + red, ABAB 4 x 120 s, golden) | GATE | 16 | NATIVESTAMP GREEN, MOTIONFUSE: PASS, red FAIL, 4 x DESKIRMISH-FIGHT: PASS, golden 6/6; READ: ON mean <= OFF mean | REACH_MOTIONFUSE_V70=off |
| A17 | Row 9 JOLT71 (decides the physics default before the frame rows) | READ | 20 | A/B PASS, C Jolt <= 1.05 x Godot Physics | REACH_JOLTBODY_V70=off; C over 5 % = Costa |
| A18 | C-SYSTICK AIBUDGET 100, ON vs OFF | READ | 10 | ON mean <= OFF + 2 % | REACH_SYSTICK_V70=off |
| A19 | Row 24 CPU savers: AIBUDGET 100 + 200, all ON vs SKINJOB / AIHOT / FXBUF off | READ | 15 | ON <= OFF + 2 % per saver | REACH_SKINJOB_V70, REACH_AIHOT_V70, REACH_FXBUF_V70 |
| A20 | AIBUDGET-200 profile (R4 scout, 60 s) + CP2 crowdpass draw ms | READ | 6 | SCOUT PASS + PROFSRV PASS x 2; CP2 on <= 0.80 x off; the TSVs = the C++ go/no-go | REACH_CROWDPASS_V70=off (no gain) |
| A21 | Row 8 C22 flyinfog A/B | READ | 15 | ON p95 <= 16.7 ms, median <= OFF +5 %, draws <= 1,000 | REACH_FLYINFOG_V70=off |
| A22 | Row 10 wavemix | READ | 20 | SURV-PEAK ON p95 <= 16.67 ms, draws <= 1,000 | REACH_WAVEMIX_V70=off |
| A23 | Row 11 wavevar | READ | 25 | gauge PASS, WAVEVAR lines at the 5 times, p95 bar | REACH_WAVEVAR_V70=off |
| A24 | Row 12 C20 soldier cap 200 (NO -Apply) | READ | 15 | n=200 mean <= 8.33 and p95 <= 16.7 ms, all 3 rounds | none: cap stays 140 |
| A25 | C29 first-kill hitch (W9, killwarm ON as shipped) | READ | 6 | kill1 +0 close to kill2 +0; the PC's COLD list | REACH_KILLWARM_V70=off only if worse |
| A26 | C30 Trebuchet air frames (W9) | READ | 15 | readout: TREB150 vs TREB150_HIDE vs GROUND | none |
| A27 | C-COLD cold-load sweep (AA2) | READ | 5 | COLDSWEEP summary; COLD lines over 20 ms on demo paths | none: readout |
| A28 | Row 6 Gemini 3/5 | GATE | 10 | BOMBROOF + SPLASHSTARVE RESULT: PASS, SURV-PEAK: PASS | the switch the row names |
| A29 | Row 7 Bastion G21b | READ | 10 | G1-G4 0, reds 1, B1-B3 PASS, X1 0 | the failing gauge's switch |
| A30 | Row 13 H4 flight feel (59 rows) | READ | 30 | exit 0, results.json | the row's craft switch |
| A31 | AA1 n09/n10 recorder (32 runs, contactcap ON vs OFF) | READ | 30 | diagnosis: README "How to read" | none: contactcap stays ON |
| A32 | W8-1 shadow / vibrancy look sheets (windowed) | READ | 5 | 10 sheets W8_*.jpg, sent to Costa | none |
| | **Block A total** | | **~5.5 h** | | |

Why this order: DLLs first (every native row is void before A02 GREEN). Then the data writer (C27), because the golden must see the baked data.
Then golden and tier, the cheapest stop signs. Then the short gauges. MF3 sits last among the gates because it is the first long run.
The frame rows follow, with JOLT71 first, as Y1 asked. Diagnostics and look sheets go at the end, because they never block a ship.

## Block B: a person at the screen (~45 min, any time after A05 passes)
| Row | Min | PASS | Flip |
|---|---|---|---|
| 18 firsthelp: FH gauge + shop open = 0 reticles, no weapon panel | 5 | R5 row 18 | REACH_FIRSTHELP_V70=off |
| 22 savehard: move volume 2 s, quit at once, cfg holds it | 2 | R5 row 22 | REACH_SAVEHARD_V70=off |
| v7e seathelp: seat toast second line | 3 | by eye | REACH_SEATHELP_V70=off |
| W4 pad look | 3 | by eye | as W4 README |
| W7 tac map (M): buildings, vehicles, figures near, squad posts far | 5 | all four show; box-and-wing vehicles = no tacmap GLBs on the PC (expected cause) | REACH_TAC3D_V70=off |
| C22 still: no ground chunks popping on the fly-in | 3 | by eye | REACH_FLYINFOG_V70=off |
| stormspace: one survival run past 15:25, waves one slot apart | 17 | by eye + log | REACH_STORMSPACE_V70=off |
| 23 envgate on the exported exe: PLAY_SAFE, SURVIVAL_JOIN, Tests menu | 7 | every row launches its env | REACH_ENVGATE_V70=off |

## Block C: two machines, PC host + laptop joiner (~95 min, last)
| Row | Min | PASS | Flip |
|---|---|---|---|
| SN0-SN4 sightnative on LAN, arm A as cut, arm B with REACH_SIGHTNATIVE_V68=on on both bats (X4 PC_ROW_SIGHTNATIVE_LAN.md) | 25 | SN1 0 SCRIPT ERROR; SN2 host p95 B <= A + 0.5 ms; SN3 waves + joiner kills; SN4 no crash | any FAIL: keep the LAN off line, write the reason in lanoff.json |
| 19 ghost shells (WMPAIR + by eye) | 10 | WMP-VERDICT PASS, >= 80 % burst | REACH_GHOSTSHAKE_V70, then REACH_GHOSTSTEP_V70 |
| 21 exit paths (quitlobby, pilotdeath) | 8 | EP-QUITLOBBY + EP-PILOT-RIDER PASS | REACH_EXITLIFT_V70=off |
| v7e vehhitauth: joiner hits a host Warthog on foot and from a seat | 5 | hits land within the 16 m / 90 m limits | REACH_VEHHITAUTH_V70=off |
| 20 netinterest soak + 25 N4 rehearsal (host + joiners) | 30 | n4_result.json 10/10; far soldiers move about once a second | REACH_NETINTEREST_V70; beacon REACH_BEACONBIND_V70 |
| Y4 SAFE fallback: host lan/SAFE_HOST.bat, laptop lan/SAFE_JOIN.bat | 15 | joins, starts, spawns, HUD (J60-LOAD/SPAWN/HUD); J60 HOST/HITCH frame rows are PC-only | none: this IS the fallback |

## Files
- G22_RUN.ps1 (Block A runner; PSLINT GREEN), G22_RUN.bat (CRLF wrapper; BATLINT GREEN). Hardened for Windows in BB8 (../BB8/HANDBACK.md: bat quoting via temp .cmd, per-row result folders, UTF-8, exit codes 0/1/2, preflight).
- fixture_check/: the runner's own check in the cloud (pwsh 7 on Linux, stub scripts). Every other row SKIPPED, as designed.
  - Pass case: A02-A04 OK. A05 tier stub RED: FAIL, STOPPED at A05.
  - Red: golden stub with 5 PASS + 1 FAIL: FAIL "5 of 6", STOPPED at A04.
  - Not run on Windows here. The .bat calls copy K4's PC_RUN_V7C.bat pattern, which the PC has run.

## Known gaps (said, not fixed)
- tests/v70systick/systick_ab.sh `play` mode calls xvfb-run, which Windows Git Bash does not have. A15 runs the headless `fight` arm. A18 gives the frame half.
  The play-mode order trace on the PC needs a script change (no xvfb when not on Linux).
- READ rows with no fixed result string (A12, A13, A21, A29, A30) are checked only for "printed something of its own". Their real verdict is the R5 read.
- The SPLASHSTARVE flip env name is a GUESS in R5 (check the row log header).
