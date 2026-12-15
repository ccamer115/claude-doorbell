# P6 SOAK6: 6-player, 3-hour LAN soak with perfmon_v70 as the readout (Claude2 cloud, FF3 thread, 08:30Z 15 Dec)

Base PC main 40c89b29 (+ FF3 rebase, not needed by the script). Diff P6_soak6_on_40c89b29.diff (sha aaced49e, tests only; git apply --check clean on plain 40c89b29).

## What runs
- Host + 5 joiners, the real game scene through tests/v70pairsoak/ps_soak.gd roles (host; J1-J4 scripted plans: rifle, grenade, tank, craft, strike, buy, chat, swap, then rifle until the end; J5 leaves at its cycle 4 and rejoins once).
- Env = the shipped LAN list (tools/buildloop/bats_lan/SURVIVAL_JOIN.bat) on every process; perfmon_v70, longrun_v70, growcap_v70 as in data (ON). Strike forced on (the LAN list still has it off; the PC removes that in G22).
- Every 20 s the host prints PSH LEAK (roster, seats, book, marines, gone-peer leftovers, nodes, objects, memory), PSH PERFMON (perfmon_v70's line: frame p50/p95/p99/worst, hitches, AI ms, physics/process ms, per-peer RTT/loss; plus resources, marker_rows, longrun pool stats) and PSH CHURN (nodes added / fresh materials since the last line).
- Cloud/Linux: `tests/v70soak6/s6.sh <port> [minutes] [tag]`. PC: `tests\v70soak6\PC_ROW_SOAK6.bat [MINUTES] [PORT]` (host WINDOWED for real frame times, joiners headless on the same PC; batlint GREEN; written in the cloud, not yet run on Windows).
- Judge: `tests/v70soak6/s6_judge.py <log dir>` -> S6 rows + S6 RESULT GREEN/RED.

## Expected ranges (the judge's limits; host, steady part = from 10 min after all joined)
| row | limit | cloud trial (30 game min, 0.3 h steady) | why |
|--|--|--|--|
| S6-NODES live nodes growth | <= +3,000 /h | +296 /h (22,125 -> 21,504) | the soldier/vehicle counts are capped, FX carriers pooled: plateau |
| S6-OBJS all Objects growth | <= +20,000 /h | +167 /h | growcap/sharecap bound the books |
| S6-RES Resources growth | <= +2,000 /h | +0 /h (1,376 flat) | materials/meshes reused, not made per shot |
| S6-MEM_MB static memory | <= +150 MB/h | +16 MB/h (838 -> 840) | cloud headless; the PC number replaces it |
| S6-MARKERS marker_rows | <= 5,000 | max 30 | longrun keeps the newest 4,000 |
| S6-CHURN nodes added | <= 40 /s mean | 25.9 /s | v7a before longrun: ~88/s (3 players) |
| S6-PLAYERS remotes at end | 5 | 5 | J5's rejoin counted once |
| S6-ORPHANS gone-peer seats/marines/book | 0 | 0 | rejoin carry (ff3mfix) |
Frame rows (PC only; the cloud's 6 processes on 4 cores make frame ms meaningless: trial p50 34 ms, p99 312 ms):
- perfmon p99 in the last hour within +20% of the first steady hour; hitches_window not rising; net_rtt_max < 50 ms and loss < 1% on 127.0.0.1.

## Red (seen failing)
judge_red_synthetic.txt: a host log with +10,800 nodes/h, marker_rows to 7,970 and 50 nodes added/s -> S6-NODES, S6-MARKERS, S6-CHURN FAIL, RESULT RED, exit 1.
Not run: the same soak with REACH_LONGRUN_V70=off (09_LONGRUN already measured churn off 88/s vs on 10.6/s at 3 players); add it on the PC if there is time (set "REACH_LONGRUN_V70=off" before the bat).

## Cloud notes (guesses marked)
- Host SCRIPT ERROR lines 103k in 30 min: "set_meta in base Nil" + "Assertion failed" every frame, cloud stand-in art (no real models in this container). Guess: absent on the PC; the judge reports the count, it does not judge it.
- longrun pool stats stayed 0 here (the Astra N07-B8 carriers are not in this cloud rig), so the PC run is the first real pooled soak at 6 players.
- The host game clock ran ~1.7x slower than wall time under 6 processes: a 180-min PC row will take longer than 3 h if the PC is loaded the same way.

The Jolt thread's unrun draft (DRAFT_from_jolt_thread/) is left in place; this delivery replaces it (same idea, plus ranges from a real trial). One idea from it worth adding on the PC: J5 leaving/rejoining every 30 min instead of once.
