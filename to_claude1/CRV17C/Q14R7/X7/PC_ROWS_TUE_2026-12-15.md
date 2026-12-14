# PC rows owed for Tue 15 Dec 14:00Z: one file (X7, refill 8; Claude2 cloud, 14 Dec ~20:45Z). Fiction: a video game.
Base: **PC main cdd5b0f4** + tonight's stack (each row names its diff if it is not landed). `G` = `Godot_v4.7.2-stable_win64_console.exe`, run from the tree root, one Godot at a time.
Sources: Q27 morning list (QUEUE_NEXT/Q27/PC_ROWS_2026-12-14.md, rows marked Q27-xx; it was written on 3b73c817, so skip any you already ran 14 Dec), every 14 Dec handback after 13:28Z, and every OFF_BACKLOG row dated Tue 15 Dec.
Owner: **PC** = Claude1's PC lander (Windows, real art). **LAP** = laptop L0 (no timed number read, laptop caps apply). **PAIR** = PC host + laptop joiner. **COSTA** = a look only Costa can judge (PC windowed).
Every switch row's red is its `REACH_<NAME>=off` unless the row says otherwise. Timing rows: quiet PC, ABAB, same seed, pck vs pck, not in 19:45-20:15Z / 23:00-23:40Z. All "expected" numbers are from the cloud or a handback guess; the PC number is the one that counts.
**Decisions riding on these rows** (OFF_BACKLOG): PASS -> ON in the 15 Dec cut; FAIL -> removed Wed 16 Dec, unless the row says otherwise.

## A. First (gates and goldens on the landed stack)
| # | row | command | expected | owner | source |
|---|---|---|---|---|---|
| A1 | Golden 6/6 on the stack | `python -I tests/golden/run_golden.py check` | 6/6; boot_world moves only for re-records named in the stack (NOSPIRIT, stallpair flight_tape, bfland gear ray) | PC | Q27-A1, R2K b3, U8, R2N |
| A2 | Rule gates | swreg / dupkeys / playsafe_gate (your PLAY_SAFE.bat) / warnscan gate / `python -I tools/rules/v70_sound_approved.py` / `tests/v70lint/lint.sh` | all GREEN; lint: 2 known stale tools only (W7 fixes them) | PC | R2B, Q28 n60 redo, Q25, W7 |
| A3 | C++ DLL pair + sight gate | copy CRV17B/DLL into bin\ (SHA256.txt); boot NOERR; `tests/v70poseguard/poseguard.gd`, `tests/v70sightcast/sightcast_gauge.gd`, `python -I tools/v70/nativestamp/native_stamp.py check .` | PASS/GREEN; with the OLD 1.0 DLL soldier_trace stays green via SIGHTGATE; red `REACH_SIGHTGATE_MIN_MINOR=0` + old DLL -> golden crashes as before | PC | Q27-A4, Q14/PCRED4, cdd README 3 |
| A4 | Replay determinism (brainfixlag) | `python tests/v70replay/replay_gauge.py --secs=60` (Windows reach_soldier DLL) | PASS; `--control=off` FAIL; then KSAME `tests/v63/determ/ksame.py` | PC | U9, Q26 |
| A5 | R2K cloud-only reds batch | each test in R2K/triage_redthread/README table with `-- --scenario=merge02_reach` (after chain 9 + 11) | the cloud-only fails go away; any left = real red, back to the table | PC | R2K triage |
| A6 | Error sweep with real art | 10-min SURVIVAL_JOIN play log, grep SCRIPT ERROR / ERROR | 0 new; rifle.gd/vehicle_v58 lines (cloud stand-ins) gone | PC | R2D, T8 |
| A7 | Hangar twice | `VERIFY_SECTIONS_ONLY='^HANGTWICE' ci/verify.sh` after R2N tier 1+2+2b | 3 rows green | PC | R2N hangar_twice |

## B. Logic rows (real art, no quiet PC needed)
| # | row | command | expected | owner | source |
|---|---|---|---|---|---|
| B1 | AAR close (aarexit_v70) | `probe_aaridge.gd` with `REACH_AAR_RIDE_ROWS=on` on cdd5b0f4 + aarexit diff (68549ec7) | AAR-CLOSE PASS + "fates" lines; `AAR_CLOSE_RED=trapped` FAIL; return the fates/"lost its driver" lines | PC | Q14R5/PC2 |
| B2 | Bastion on Rim | `git apply PC5_BASTION_RIM_on_main_cdd5b0f4.diff`; `G --path . --script res://tests/v70bastion/g_bastion.gd` (BASTION_PART=drive/nav/aa) | all parts PASS (N2 deck path, D1b seat); D8 rider: flaky in cloud, rerun with BASTION_PART=drive | PC | PC5, Q27-A13, OFF 8-10 |
| B3 | Respawnauth pair (CHEAT/REALFALL/HOSTKILL) | `tests/v70respawnauth/run_pair.sh` with the 307e3b99 rig fix, desert heights present | 3/3 PASS; REALFALL fails also with switch off = rig, not respawnauth | PC | CRV04/A load, cdd README 4 |
| B4 | Fly-in crash-land Marines | fly the fly-in into the sand fast, climb out mid-slide | 4 Marines appear after the hull stops, alive | PC | U1 |
| B5 | Seraph landing (bfland) | `G --headless --fixed-fps 60 --path . --script res://tests/v66bfflight/probe_seraph.gd -- --craft=seraph` + a hand landing + one dune slope < 25 deg | `landing_solution ok`; OFF: 1 Dec refusal | PC | Q27-A7, R3_12 |
| B6 | Pelican i93/i94 close | certutil D77_Pelican_AIR01_R4.glb = 7fdb73af...; `python tools\apply93.py <root> <pkg> --dry` all `already`; `-s tests/v67pel93/probe_pel93.gd` | PEL93 PASS; `REACH_PELSITEPAINT_V66=off` FAIL -> close both | PC | Q27-A8, R3_12 |
| B7 | Moth gauge + neighbours | `-s res://tests/v68moth/gauge_moth.gd -- --craft=banshee --hz=60,30` (Rim ON); mo08/mo10/vtolkeep/names | 10/10; LIGHTCAP off -> zspeed FAIL ~175 m/s; ZKEEPSINK off -> zclimb FAIL | PC | Q27-A5/A6, R3_13 |
| B8 | Stallpair flown rows (5) | `tests/v69stallflight/ri_stallflight.gd --row=sf_fly` Trebuchet + Ballista; TOP-REACH/CAP; Ballista hover->flight with Shift; Treb HEAVY PUSH | stall + pull-out; Treb cap 150, Ballista Shift 235; push to 32 m/s; flight_tape re-record | PC | Q20 stallpair |
| B9 | Gear rows (geardmg_v67 ON diff held) | `tests/.../gear_core.gd` + `gear_pair.gd` on cdd5b0f4 + geardmg_v67_ON_..._HELD.diff | PASS -> ON in the 15 Dec cut | PC | W6 row 65 |
| B10 | Gear low (gearlow_v70) | Trebuchet low pass < 10 m at speed | no auto-retract; crash = hull contact only | PC | Q28 n52 |
| B11 | FFX02 movers | `tests/v66ffx02/unit_ffx02_movers.gd` on + `-- --red=off` (ffx02_movers_ON HELD diff) | PASS / red FAIL -> ON | PC | W6 row 54 |
| B12 | Fallguard Rim basin | drive a vehicle into a Rim basin below -45 m | no teleport | PC | FALLGUARD |
| B13 | Strike range ring | joiner calls a strike just inside the ring and just past it | inside fires; outside = refused line, no points spent | PAIR | U3 redteam_FF3 |
| B14 | Storm queue stand-down | survival to 20:00 with troops alive | `ENDLESS stand-down: D ...`; `REACH_STORMQ_V70=off` no STORM WAIT line | PC | Q27-A14 |
| B15 | Save round trip | ONESAVE59 ROUND (`tests/v59/test_onesave.gd`) on the stack | PASS (sessfresh ON) | PC | U8 |
| B16 | Cloud-art gauges | `tests/v70g19fix/test_g19fix.gd --arm=brake` (airbrake), `tests/v69stallflight/stallflight.gd --arm=slowlevel --control=stall50` (dbstall50), `tests/v58/test_covkit.gd` (hitfill), `tests/v70remotewatch/ri_remotewatch.gd`, `tests/v70vsync/ri_vsync.gd` (vstate) | each PASS, its red FAIL | PC | U6 GAUGE_RUN |
| B17 | NOSPIRIT log red | play log, `REACH_DESERT_NOSPIRIT_V70=off` | off prints the R22 line, on does not | PC | Q27-A11 |
| B18 | Sound playlog | `G --audio-driver Dummy --fixed-fps 60 --path . -s res://tests/v70approvedsnd/g_playlog.gd -- --secs=600` | PASS, 0 CUT/GENERATED | PC | Q27-A12, U6 |
| B19 | Crash roll split | g19fix_02 F windowed with `REACH_CRASHPROF=on`, Cicada 0/1 death | CRASH-ROLL-SPLIT timings returned (first PC slot) | PC | Q28 n48 |
| B20 | Fuzz on real tree | `tests/v70fuzz/fz_host.sh` + `fz_join.sh` | no crash/hang/new error; no terrain_view:95 | PC | R2E |
| B21 | Netpair suite | `GODOT=... tests/v70netpair/run_all.sh` | NETPAIR GREEN | PC | W3W4 |
| B22 | Unchecked fixed tests | run any of the T9-fixed tests needing desert/art (rim_drives, deslight, shadowlook) | a FAIL now exits 1 | PC | T9 |

## C. Timing / memory rows (quiet PC, ABAB)
| # | row | command | expected | owner | source |
|---|---|---|---|---|---|
| C1 | AIBUDGET 100 + 200 | `bash tests/v63/aibudget/run.sh` 100 and 200, 3 runs each; then env-off arms: SQUADBRAIN+SQUADDECIDE_V66, AIGREN_V70, AIFIREMOVE_V70, HITFILL_V70, NEARMISS+FRIENDREACT_V70 | number on record; each V70 arm within 0.5 ms (note: --arm=base does not turn V70 switches off) | PC | Q27-B1, W9 |
| C2 | Survadmit host 15:30 | survival host ON vs off, fps p50/p99 + peak live | decides survadmit ON 15 Dec | PC | OFF 119 |
| C3 | AI-01 Q13 + J-23 | Q13/FRAME_COST_ROWS.md, J-23 rows 1-3 (set env explicitly) | each ON arm within 0.5 ms | PC | Q27-B3/B4 |
| C4 | Terrain S1/S2 + rockfar + rockpal + ftkkit | `tests/v70rockrange/TIMING_TERRAIN_S1S2.bat` T0/T1/T2; J-42 arm D vs C; rockpal 4-arm; FTK walk | rockrange/rockvar ON if T1 in budget; rockfar only if D beats C (+67-103 draws), else removed 16 Dec | PC | OFF 101-102, 142-144, Q27-B7/B9 |
| C5 | Draw-merge 4 | DRAWMERGE_4: citylod, vehcard, vehlot, vehparts each vs off, pck walk | ON the ones that save draws without frame loss; rest removed 16 Dec | PC | OFF 26/131/133/135 |
| C6 | DESTICK30 | 30 Hz soldier tick vs 60 | ON only if frame wins and GAIT holds; else removed 16 Dec | PC | OFF 36 |
| C7 | perf_v61 spikes | SPIKES61 3-min --land windowed + GAIT/GAITR7 ON vs off | GAIT green, no rise over 33 ms | PC (fallback LAP) | OFF 95 |
| C8 | U9 fixlag worst wait | frame row with brainfixlag ON (16 ms cap) | no frame over the cap from the wait | PC | R3REVIEW |
| C9 | R2L call counts real | `tools/v70/tickcost/instr.py <copy> --scratch`; `arm.sh on` / `off` with 100 soldiers | top 10 named; gdprof the top 10 | PC | R2L, R3_5 |
| C10 | ENDLESS memory leak (Titan Beetles) | 30-min ENDLESS host `tests/v70drift/ri_drift.gd`, then endless beetles max 0 | does the real build grow +38 MB/min? flat without beetles = walker/terrain_collide | PC | R2H (top priority) |
| C11 | Memory why | `tests/v70memwhy/mem_why.gd` windowed + headless (mem_why_probe diff, REACH_NOGRAB=1, no MW_TEXREAD) | return both files (PC 2.27 GB vs cloud 760 MB split) | PC | R3_17 caps |
| C12 | LAN memory A/B | 30-min host + joiner: sharecap on/off, growcap on/off (PS_GROWCAP=1 census), smlogcap Kerel soak `tests/v70memsoak/ri_kerelsoak.gd -- --mins=30` | ON curves flat-ish | PAIR | R3_17, T2, T3, R2F |
| C13 | Leak troops | `LK_S=1500 LK_EVERY=100 tests/v70leaks/...` | no growth with troops alive | PC | T5 |
| C14 | Tilecap frame | terrain cap A/B on real heights, rebuild cost per tile | within noise | PC | R3_17 caps/terrain |
| C15 | NOSPIRIT G200 + cold load | G200 walk off vs on; load ledger cold + warm | ON <= OFF | PC | Q27-B6 |
| C16 | Remaining Q27 timing | snapchunk send ms, i132 rows.sh, tacmap shader, joiner-hit, bastion frame, packsign boot | as Q27 B5, B10-B13, B15 | PC | Q27 |

## D. LAN pair rows (PC host + laptop joiner, real art)
| # | row | what to do | expected | owner | source |
|---|---|---|---|---|---|
| D1 | Full PLAY_SAFE A/B + mixed build | Q27-C1, C3 | both play; no forced seat exits | PAIR | Q8 |
| D2 | Seat swap, seat confirm, seat claims | Q27-C2, C8; seatconfirm race | FF1 0 AIRCLAIM lines; loser never lifted | PAIR | Q8, Q24 |
| D3 | Respawn / cmdbudget / lanbind | Q27-C4..C6 | as Q27 | PAIR | CRV04/A |
| D4 | 45+ vehicles | spawn/late wave with 45+ vehicles | joiner sees all move; `REACH_VSNAPCHUNK_V70=off` freezes past row 41 | PAIR | Q29 |
| D5 | Marines buy/follow, holdwalk | Q27-C9..C12 | as Q27 | PAIR | Q14, J-20 |
| D6 | Bastion LAN rider | joiner on deck while it drives | carried (D8 gap) | PAIR | OFF 8-10 |
| D7 | Real-model rejoin crew | rejoin with a Millipede/Scorpion crew | Marines carried (ff3mfix part 5) | PAIR | R2F |
| D8 | Far joiner cost | joiner 400 m away, host p95 desfarall/rockall | within 0.5 ms | PAIR | Q27-B14 |

## E. Looks (COSTA, windowed) and laptop rows
| # | row | what | decides | owner | source |
|---|---|---|---|---|---|
| E1 | CROSSBOW_SWAP_LOOK | crossbow_merge + crossbow_fx HELD diffs, board it | ON by 14:00Z on pass (ruling item 2) | COSTA/PC | W6 48-49 |
| E2 | DRAWBRIDGE_R4B_LOOK | drawbridge_merge + r4b HELD diffs | FAIL -> both removed 16 Dec | COSTA/PC | W6 51-52 |
| E3 | TREB_FX look | ffx02_trebuchet_fx HELD diff | FAIL -> removed 16 Dec | COSTA/PC | W6 55 |
| E4 | ELEPHANTDROP look | new wall line on the demo map | ON or stay off | COSTA | OFF 40 |
| E5 | units_skin look + 100-soldier row | skinfold ON | ON or stay off | COSTA/PC | OFF 129 |
| E6 | tacmapreal splat | OFF_REASON.md R1-R4 windowed | ON in 15 Dec cut if green, else removed | PC | T10 |
| E7 | GUNLOOK-BINDS + recoil/rotary/salvo bind list | 11 binds windowed | bind list decided | COSTA | OFF 98/103/105/126 |
| E8 | Listen rows | base guns, craft guns (3D at muzzle), Trebuchet missile film (TREBMISSILE-FILM) | sounds read right | COSTA | Q28 n60/craftgunsnd/n51 |
| E9 | Ghost/Moth/Dragonfly bolts | boltspeed/firerate/lightbolt look | looks right | COSTA | OFF 20/59/82 |
| E10 | Drawbridge fire + cockpit, hudcentre | RMB pairs from cockpit + chase; borecache + hudc windowed + perf walk | no bore-ray stall | PC | Q28 n50, OFF 77 |
| E11 | BALLISTA_FX | only after an art socket remap (FAN_TILT_L/R) | else removed 16 Dec | PC | W6 46 |
| E12 | Pelsite LIP95 + crashbake look | LIP95 01g + frame; pattern_desert + clip | ON stays | PC | OFF 93/29 |
| E13 | Q27 looks D1-D10 | as Q27 | as Q27 | COSTA | Q27 |
| L1 | n18 storm ABAB spike count | laptop storm row | PASS -> ON, FAIL -> removed 16 Dec | LAP | W6 84 |
| L2 | poolwarm Vulkan compile count | laptop | same | LAP | W6 96 |
| L3 | PACKSIGN-CUT | first reach_build cut that ships raw_bundle.pck.sha256 | then land packsign ON diff | PC | W6 90 |

## Not on Tue (dated later, listed so nobody hunts for them)
objectives_v59 + rungpreset_v59: Wed 16 Dec (tests/v59/mapb GOAL/DESTROY/LIVE). gravlift/beetlefit, noseout, pathfix, beam_contact: Mon 28 Dec / after the demo.
