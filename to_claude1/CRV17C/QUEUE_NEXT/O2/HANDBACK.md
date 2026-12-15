# O2 (refill 25): NEW_ITEMS N13-N20, DONE (Claude2 cloud, 15 Dec 06:20Z)
Base v7c (= archive 11273cdc + REVIEW_STACK_v6v7c, tree /home/user/w/o2 commit bb7efc89). 5 new switches, all ON, each gauge GREEN and its red seen failing; v70 tier rows added (5/5 OK).

| Item | Result | Switch | Gauge (red) |
|---|---|---|---|
| N20 player net ids | ids stay under 100: first 98 joins get 2..99 exactly as before, then the lowest free id is reused; all 98 in use = clean REFUSE "no free player slot". Off: 120 cycles reach id 121 (100 = first soldier) | playerid_v70 | tests/v70playerid (PI1/PI3 fail) |
| N13 rings | MEASURED all 4 first. Only the recorder ring copied per push (slice of 256 = 7.7 us a line); now a fixed ring, 0.74 vs 8.36 us, same content/order. vehnet hist 0.22 vs 0.12 us, surv window 0.21 vs 0.12 us (< 0.01 ms a frame; 3 other gauges write surv._frame_ms): left. effects particles leave from the middle: not a FIFO | rings_v70 | tests/v70rings (RG2 9,744 copies) |
| N18 pump budget | the pump stops at 2000 packets or 4 ms a frame, rest read next frame in order; orders max 32 a tick. Real ENet: 5,000 packets over 4 frames [1536,1568,1696,200], 0 lost, in order. Off: 5,000 in one frame | pumpbudget_v70 | tests/v70pumpbudget (PB1/PB3) |
| N19 load guard | MEASURED: Godot 4.7.2 plain load() of an in-flight threaded path JOINS it (same object, IN_PROGRESS->LOADED, requester still gets it). No runtime guard added (would change nothing). Lint tools/v70/loadguard (table/check/selftest): 10 request sites, 0 mixed literal paths | none | probe tests/v70loadguard/g_loadjoin.gd, lint selftest red |
| N15 blast LOS | host casts a ray from the joiner (body eye, or its ride +2.5 m) to the claimed point for T_VHIT, small/plasma T_VBOOM, small/medium/plasma OP_AIRHIT; a StaticBody3D more than 2 m before the point = refused. Vehicles, the target and anything under it (walk floors) passed through; a grazing line gets a second ray 0.5 m up. Arcs (heavy/blast/missile) NOT checked | blastlos_v70 | tests/v70blastlos (BL1 paid through wall) |
| N14 log level | crash_dump uses try_lock (a crash while another thread held the recorder mutex wrote NO file: now written in 87 ms); session.say + surv.say lines are crash-trail crumbs; REACH_LOG_LEVEL=w/e mutes those info lines (default prints as before) | loglevel_v70 | tests/v70loglevel (LL1 no file, LL2 no net lines) |
| N16 native pin | gate: native_stamp.py check now RED for a native/ library with no stamp and for bin/DLL_SHA256.txt naming a sha the stamp does not record (last line per binary = current). Was RED on reach_ai; reach_ai stamped from the I10 cloud build (its source == v7c reach_ai). SConstruct pin (REACH_GODOT_CPP for all 3, pinned c83a6514 check, repo-relative out) = PROPOSAL only: N16_nativepin_SConstruct_PROPOSAL_PC.diff (changes src sha -> PC rebuild + restamp). PC row | tool gate | selftest reds; check on v7c native GREEN |
| N17 buildloop in git | Costa's tools (spec: ask first). Not touched. Row for Costa | - | - |

## Checks
- Real-ENet net suite tests/v70netpair/run_all.sh on the O2 tree: NETPAIR GREEN. Real LAN join smoke (j60_pair lobby) PASS: LOAD/SPAWN/HITCH/HUD/HOST, 0 SCRIPT ERRORs from O2 files (71 cloud nil-art each side, same files as always).
- 5 existing claim gauges (airclaim, rg5_08, rg5_10a, e2_airhit, g_ff3m): same exit with blastlos on and off, 0 "through a wall".
- Gates: swreg GREEN, playsafe_gate GREEN (286 switches, bat = v7c + 5 lines), warnscan GREEN, v70 tier 5/5 OK, hdr written. dupkeys RED is pre-existing on v7c (values.pool_max hotalloc/longrun NEW, values.wait_s autorejoin = O6), not O2.
- O2 code diff and M6 code diff stack clean on v7c.

## Frame cost
pumpbudget only lowers a backlog frame (normal play is far under the caps). blastlos: one ray per accepted straight claim (rate-capped). loglevel: say lines also crumb (not per frame). No PC frame row needed beyond the usual stack bench.

## Files
O2_code_on_v7c.diff (no swreg), O2_full_on_v7c.diff, swreg_entries_O2.json (merge by key), PLAY_SAFE_add_O2.txt (5 lines), N16_nativepin_SConstruct_PROPOSAL_PC.diff (PC only, not applied).

## Not done (rows)
N14 project-wide Log autoload + VERDICT channel for gauge lines (every gauge greps print output: a separate job). N16 SConstruct change + restamp on the PC. N17 needs Costa's OK.
