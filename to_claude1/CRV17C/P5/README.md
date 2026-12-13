# CRV17C P5: hostile-joiner red team (Claude2 cloud, 13 Dec 19:17Z). Fiction: a video game. Feeds D2 (cheating bar).
Real 2-process pair on 127.0.0.1 with the SURVIVAL_JOIN.bat env, Godot 4.7.2 headless. The joiner is a scripted cheater: it builds packets by hand and sends them over its own ENet link.
- **Cut** = 8d973774 + I5 v3 + main 895bbfae + N1 v1 (tokenkick, ctlrole). drivewall2 is not in N1 yet.
- **Monday** = cut + M2 + M1 (resolved, per N4) + J10 gauge + M3 + J8 hook + M4 + the M8 2-line fix.
- Damage is "raw" on a craft the host pins 120 m from the joiner's body, with its hp set huge so every paid claim counts.
- Logs: logs/. Table: logs/table_cut_vs_monday.txt.

| # | attack | cut (tonight) | Monday | host cost | fix |
|---|---|---|---|---|---|
| 1 | forged craft hit "heavy" | **OPEN** 6,649 raw/s | partly 230 raw/s | kills any craft in reach in s | M1 (Monday) |
| 2 | forged "small" (90/claim) | partly 578 raw/s | partly 578 raw/s | | D4 small budget (not built; ~200/s) |
| 3 | forged "blast" / "missile" | partly 913 / 1,140 raw/s | same | | not built (E2: 200 cap x 8/s) |
| 4 | **NEW: forged hit on a parked UNSC craft** | **OPEN** 37,440 raw in 6 s | **OPEN** 1,296 raw in 6 s | griefing: our own parked craft (no crew, team "") die | not built. AirDmg skips the team check when the craft has no crew; survnet has no team test |
| 5 | forged soldier hits (T_HIT) | code read: partly, 150/claim x 24/s = 3,600 dmg/s on a visible enemy; friendly refused | same | | D4 (not built). Not runnable in the cloud (no soldier art); PC row owed |
| 6 | seat steal (driver seat the host holds; release of it) | blocked | blocked | 0 | in cut |
| 7 | vehicle teleport (400 m jump) | blocked (refused) | blocked | 0 | in cut |
| 8 | vehicle speed hack | partly 41 m/s on a 30 m/s car (x1.37) | partly x1.39 | | by design (max_speed_x 1.5 + 5) |
| 9 | M8 wall crossing (silence then refused) | **OPEN** CROSSED | blocked HELD | through walls | M8 fix (N1b / Monday) |
| 10 | **on-foot speed hack** (4 inputs per tick) | **OPEN** 38.4 m/s vs 9.9 legit (x3.9) | **OPEN** x3.7 | runs 4x everywhere | not built: the host's 4-a-tick catch-up has no wall-time budget |
| 11 | **T_RESPAWN on demand** | **OPEN** body moved 233 m to the base, hp set full | **OPEN** | free heal + teleport home | not built (K7 noted) |
| 12 | **spawn spam (REQBUY x50)** | **OPEN** 50/50 passed the host's checks (no points check for "net" seats) | **OPEN** | free vehicles up to the free pads | not built. Cloud factory makes none (no art); PC row owed |
| 13 | K5 roster / welcome / refuse forgery | blocked | blocked | 0 | in cut (ctlrole, N1) |
| 14 | T_CHAT spoof to the host | **OPEN** forged "Host" line shown on the host | **OPEN** | social only, not relayed | not built: add T_CHAT/T_START to ctlrole |
| 15 | HELLO rename mid-game | partly, renamed to "Host 2" (dedup stops "Host") | partly | name confusion | not built |
| 16 | J9 heldtoken replay (2nd link, same token, live owner) | blocked, owner not kicked | blocked | 0 | in cut (J9 kicks only a silent twin; token never sent out, 64-bit random) |
| 17 | chat flood 500/s | partly: 2,050 lines relayed in 4 s, frame OK | partly | spam on every screen | not built (no chat rate limit) |
| 18 | order flood 2,000/s | blocked, frame max 172 ms | blocked, 217 ms | | in cut |
| 19 | input flood (2,560 records a frame) | partly, frame max 498 ms | partly, 344 ms | hitches (cloud CPU) | not built |
| 20 | 1 MB + 60 KB packets | blocked | blocked | 0 | in cut |
| 21 | truncated packets, 18 types | blocked | blocked | 0 | in cut |
| 22 | save / identity abuse | blocked (code read): no packet writes the host's save; a held body needs name AND token | same | 0 | in cut (E9 sha, heldtoken) |

**For D2 (cheating bar):** Monday closes the big damage lie (1) and the wall crossing (9).
Still open after Monday, all cheap to fix, in priority order:
1. Speed hack (10): budget catch-up inputs by wall time.
2. Respawn on demand (11): accept T_RESPAWN only after a real death on the host.
3. Free vehicle spam (12): check the joiner's points on the host.
4. Friendly parked craft (4): refuse a joiner's claim on a UNSC-owned craft.
5. Chat spoof (14): host ignores T_CHAT.

My recommendation: fine for the 19-20 Dec LAN test with friends; fix 10, 11 and 12 before any build goes beyond friends. Each fix would be a small switched diff; none is built yet.

## Gauge (the planted hole is reported)
- `tests/v70redteam/p5_table.py <host_log> --expect-open <rows>` exits 1 unless every listed row reads open.
- **PASS** on the planted run (REACH_CTLROLE_V70=off): roster_forge is open (roster 2 -> 0, the host's session lost).
- **FAIL** on the clean cut (blocked), as it should. See logs/gauge_planted_vs_clean.txt.
- M8: tests/v70drivewall/m8_probe_reanchor.gd prints CROSSED on the cut and HELD on Monday (logs/m8probe_*.log).

## Files and run
- P5_redteam_tests_only_on_cut.diff (tests only): tests/v70redteam/p5_hostile.gd (host + cheater), p5_pair.sh, p5_table.py.
- Run: `GODOT=<godot> tests/v70redteam/p5_pair.sh <label> <port> [KEY=VAL]`, then `python3 tests/v70redteam/p5_table.py logs/<label>_host.txt`. P5_ONLY=<rows> picks rows. About 4 min.
- Measured in the cloud: rows 1-4, 6-21. Code read: 5, 22. Frame times are cloud CPU, not PC.
