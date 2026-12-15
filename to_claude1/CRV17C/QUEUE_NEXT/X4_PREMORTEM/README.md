# X4 (refill 33): Desert Firebase demo pre-mortem, 26 Dec. Claude2 cloud, 15 Dec. Fiction: a video game.

## v3 (09:20Z, Claude1 in/COORD_SIGHTNATIVE_0912Z.md): sightnative pending the PC row, gate GREEN
- lanoff knows a second expected state: `"expect": "pending"` (a PC row decides). sightnative_v68 now has that entry, so **lanoff is GREEN from our side** (strike = expected removal, sightnative = pending PC row). `--drop sightnative_v68` red still bites (RED, 1 unexplained). Selftest 10 cases PASS.
- Prepared, NOT applied: prepared_not_applied/sightnative_lanline_remove_on_x4v3.diff (331f3136): the line out of play_env.json, SURVIVAL_JOIN.bat re-written by batenv (BATDRIFT GREEN), and the pending lanoff entry dropped (lanoff GREEN). Apply only if PC_ROW_SIGHTNATIVE_LAN passes; if it fails, the failing row becomes the entry's reason.
- Files now: **x4_premortem_v3_on_40c89b29_v7d.diff (f58db1c2)**, patches/0001-0004 (0004 = the pending state). v2 diff/patches and the v2 prepared diff are in superseded_v2/, v1 in superseded_v1/.

## v2 (09:20Z, after Claude1's answer CRV17C/QUEUE_NEXT/in/COORD_LANOFF_ANSWER_0910Z.md, option b)
- **The lanfix hunk is dropped.** The PC removes REACH_STRIKE_V69=off from play_env.json in the G22 cut. This diff no longer touches play_env.json or SURVIVAL_JOIN.bat.
- **lanoff gate: strike_v69 is an expected-removal row** (data/v70/lanoff.json `"expect": "removal"`, date 2026-12-15). While the line is there, the row reads "expected removal" (not RED). Once the G22 cut removes it, the row reads "removed as expected: drop the entry" (not RED). Selftest is now 8 cases, PASS; `--drop strike_v69` red bites (2 unexplained).
- **sightnative_v68 stays RED** (honest: no reason written anywhere). Prepared, NOT applied: prepared_not_applied/sightnative_lanline_remove_on_x4.diff (1e0545a7: line out of play_env.json + SURVIVAL_JOIN.bat re-written by batenv, BATDRIFT GREEN, lanoff GREEN with it), and the PC pair row that decides it: prepared_not_applied/PC_ROW_SIGHTNATIVE_LAN.md.
- Files now: x4_premortem_v2_on_40c89b29_v7d.diff (64be119d, 15 files), patches/0001 lanoff, 0002 setprint, 0003 portbusy (apply in order on a clean 40c89b29+v7d checkout; the sightnative diff applies on top). v1 diff/patches are in superseded_v1/. setprint/portbusy code is byte-identical to v1 (gauge logs still valid).

Folder name: X4_PREMORTEM (QUEUE_NEXT/X4 is refill 8's older X4, net round 3).
Base: PC main 40c89b29 + REVIEW_STACK v7d (76c7ad88). There is no v7e combined diff yet (REVIEW_STACK/v7e holds only the bat); the 5 v7e switches
do not touch these files. Bat: PLAY_SAFE_40c89b29_v7e_x4.bat = the v7e bat + 2 lines (PLAY_SAFE_lines.txt).

## The 12 likeliest ways the demo fails, and the test that catches each today
Likelihood is a guess (H/M/L) from what broke in rehearsals and reviews. "Test" = what exists in the tree now.

| # | Failure on the night | Likely | Test today | Exists? |
|---|---|---|---|---|
| 1 | **A friend starts from a different launcher than the host** (SAFE_JOIN with SURVIVAL_HOST, an old copy of the bats, PLAY.bat): welcomed, then plays a different game (desync that looks like bugs) | H | **NEW tests/v70setprint** (setprint_v70) | **built here** |
| 2 | **The LAN launcher list quietly turns off a switch everyone else tested ON** (found: strike_v69 off since 13 Dec; sightnative_v68 off, no reason) | H | **NEW tools/v70/lanoff** gate | **built here** |
| 3 | **Host restarts while the old game still holds the port**: lobby says "port busy (error 20)" under an empty join code with a live Start | M | **NEW tests/v70portbusy** (portbusy_v70) | **built here** |
| 4 | Join fails: no beacon heard (Wi-Fi client isolation, guest network), Windows firewall on Public, wrong network card | H | tests/v70beaconpick, v70beaconbind, v70beaconfirst, lanpick; code fallback in the lobby. **Firewall/Public network: no test** (Windows only) | partly; PC preflight owed |
| 5 | Different build on a friend's PC (old folder) | M | tests/v70hellobuild (refuses with the build message) | yes |
| 6 | Crash at boot on one PC (stale DLL, GPU driver, missing file) | M | tools/v70/nativestamp, tests/v70errsmoke, v70crashtrail (dump + trail) | yes (driver: PC only) |
| 7 | Host overload: 6 players + waves drop the host under 60 fps, everyone lags | M | tests/v70hostbench, AIBUDGET, R6 numbers; G22 PC rows | cloud only; PC rows owed |
| 8 | Wave flood or wave stall (too many ships held, or no new wave) | M | tests/v70wavesane (--strict, 1-7 seats), v70survceilfloor, v70wavebudget | yes |
| 9 | Desync: friends don't see waves / vehicles / buys, or respawn in the wrong place | M | tests/v70n4 (6-player rehearsal 10/10), v70joiner60, v70pairsoak, respawnsync rows | yes (stand-in art) |
| 10 | A friend's Wi-Fi drops mid-game | M | tests/v70autorejoinpair, X4 (refill 8) loss rows, v70rejoin | yes (off in the SAFE bats) |
| 11 | Host quits or crashes: friends frozen with no message | L-M | tests/v70n4 HOSTQUIT, v70friendhost (hostlost) | yes (off in the SAFE bats) |
| 12 | One friend's slow PC (8 GB, 4 cores) hitches or times out on load | M | net stall grace (play_grace_s 60 s) only; refill 33 X5 is the low-end joiner run | **no** (X5) |
| also | No sound on a PC (no default device / HDMI output) | L | none (Godot falls back to a dummy driver: silent, not a crash) | no; PC check |

## Built here (each test seen failing first)
1. **lanoff gate** (tools/v70/lanoff/lanoff.py, reasons in data/v70/lanoff.json). Every off line in the LAN launcher list (data/v70/play_env.json) whose switch is ON in data needs a reason and a date. offaudit only covers switches off in data.
   - First run on v7d: **RED, 4 unexplained** (hudcentre, interpvis, strike, sightnative). hudcentre and interpvis have written reasons (PC stall fix 4 Dec; L4 manualinterp), now in lanoff.json.
   - v1 had a lanfix hunk removing REACH_STRIKE_V69=off; v2 drops it (the PC removes it in G22) and keeps strike as an expected-removal row.
   - Still **RED on 1: sightnative_v68** (ON in data, off for LAN, no reason anywhere). Question for Claude1/Costa below. Selftest PASS (5 cases); --drop red bites.
2. **setprint_v70** (ON; PLAY_SAFE `set "REACH_SETPRINT_V70=off"`). The joiner's HELLO carries a print of its launcher settings (sha + count of every REACH_* name in play_env.json + swreg.json that is set, minus machine/role lines). Different from the host's: one line in every lobby chat, "X started with different launcher settings from the host ... everyone should start the same bat pair". Mode "warn" by default so nobody is locked out on the night; data print_mode "refuse" refuses instead.
   - Failing first (session not wired): SP1, SP5 FAIL. On: 5/5 PASS (no false alarm for same settings or a real joiner; name and difficulty lines don't count). Red (-- red): SP1, SP5 FAIL. Gauge GREEN.
   - Side effects checked: hellobuild GREEN, netred2 GREEN, netauth2 GREEN, friendhost PASS, survpick PASS; linkrefuse's hook count row 7 -> 8 (the refuse mode closes its link the same way).
3. **portbusy_v70** (ON; PLAY_SAFE `set "REACH_PORTBUSY_V70=off"`). The host lobby says "Could not host", "Port 24567 is already in use on this PC ... Close it (Task Manager: ProjectReach), then start the host again", and hides the code and Start.
   - Failing first (stub): PB1, PB2 FAIL. On: 4/4. Red: PB1, PB2 FAIL. Gauge GREEN.
   - The cloud (Linux) refuses the second bind (error 20). **On Windows ENet may share the port instead of failing**; then the second host "works" and friends reach one of the two at random. PC row owed: start SURVIVAL_HOST.bat twice, does the second one say "Could not host"?

Gates on the tree: swreg GREEN, playsafe GREEN (312), hdr GREEN, swdoc GREEN, dupkeys GREEN, u5scan GREEN, ticklint GREEN, deadcode PASS, netdoor GREEN.

## Files
- v3: x4_premortem_v3_on_40c89b29_v7d.diff (f58db1c2), patches/0001-0004 (lanoff, setprint, portbusy, lanoff pending; apply in order). v2 in superseded_v2/, v1 (with lanfix) in superseded_v1/
- PLAY_SAFE_40c89b29_v7e_x4.bat (fee93e72), PLAY_SAFE_lines.txt
- logs/: lanoff_v3_check (GREEN), lanoff_v3_drop_sight_red, lanoff_v2_check (RED on sightnative only), lanoff_v2_drop_strike_red, lanoff_selftest (8 cases), setprint and portbusy gauge runs (v1 lanoff logs in superseded_v1/)
- The V5 safe pair (QUEUE_NEXT/V5/v7e_pair) predates these 2 switches: re-cut it with lansafe after this lands (lansafe check against the x4 bat would be RED on 2 lines).

## Questions (max 3)
1. sightnative_v68: ON in data, off in the LAN launcher list, no written reason. ★ Run PC_ROW_SIGHTNATIVE_LAN.md, then apply the prepared diff if it passes.
2. setprint on the night: warn ★ (nobody locked out) or refuse?
3. PC row: Windows double host bind (see portbusy).
