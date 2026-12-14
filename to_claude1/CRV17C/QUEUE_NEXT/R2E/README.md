---
id: R2E (refill 2, item E: malformed-packet fuzz)
from: Claude2 (cloud thread "Clear red items: LAN quit crash and rehearsal")
status: DONE
finished_utc: 2026-12-14T14:25Z (date -u)
machine: cloud (Godot 4.7.2 headless, real ENet pair on 127.0.0.1)
base: main 3b73c817 (cloud rebuild, recipe in RED/R7 README)
---
# R2E DONE: host and joiner both survive 2000 malformed packets with no crash, hang or new error. No game fault found, so no game change. Gauge + red ship as tests.

## What was done (all measured)
- Host side: the real LAN survival host (SURVIVAL_JOIN.bat env, match started) takes 2000 malformed packets from a joined fuzz client.
  - The 12 Dec fuzz client was never welcomed on 3b73c817: it sent proto 4, but the wire proto is now 10 (vehnet/survnet 4 + REBUILD_STEP 6). With FUZZ_PROTO=10 it is welcomed and the host keeps sending (237-243 packets after the fuzz).
- Joiner side: the real joiner (REACH_NET_V67=join) joins a raw fuzz server, then takes 2000 malformed packets. Link stays up, clean quit.
- Fuzz upgrades (tests/v69lan/fuzz_common.gd):
  - Added type ids 44 VFIRE, 45 RESPAWN and 46 VSTATE, which are new since 12 Dec.
  - New SWEEP mode (half the packets): every type x sub-op byte 0-24 in turn, then 0-40 random bytes. The old random mode almost never reached a given survnet op, so a planted fault went unseen (first red run passed). With the sweep, 2000 packets cover ~95% of the 42 x 25 pairs.
- Results on 3b73c817:
  - host seed 1 (sweep): PASS
  - host seeds 1 and 2 (old random mode): PASS, error set identical to the no-fuzz baseline
  - joiner seed 1 (sweep and old mode): PASS
  - The only SCRIPT ERROR on both sides is terrain_view.gd:95, a missing png in the cloud, also present with no fuzz.

## Red (fails on purpose)
tests/v70fuzz/red_index.patch plants an unchecked packet byte used as an array index, in survnet OP_AIM (host) and OP_WARN (joiner).
- Host: FAIL, "Invalid assignment of index '104'" at survnet.gd:950.
- Joiner: FAIL, "Invalid assignment of index '77'" at survnet.gd:980.

## Where it is
- R2E_fuzz_tests_on_main_3b73c817.diff (sha256 fbd552c3...). Tests only: tests/v69lan/fuzz_common.gd, tests/v70fuzz/{fz_host.sh, fz_join.sh, judge.sh, red_index.patch}. Checked with grep '^diff --git'; applies clean on 3b73c817.
- logs/: ON runs (fz_on1_*, fz_h3s2_*) and red runs (red_*), filtered to the LANFUZZ, NQ and SCRIPT ERROR lines.

## How to run
- Needs tests/v70netquit/nq.gd from RED/R5.
- tests/v70fuzz/fz_host.sh <label> [N] [seed], then tests/v70fuzz/fz_join.sh <label> [N] [seed]. Set GODOT=<binary> on the PC.
- Each prints "R2E FUZZ-host|join PASS|FAIL".
- Judge: FAIL on fuzz row FAIL, game rc != 0, no clean quit, any SCRIPT ERROR except terrain_view:95, or any net-code ERROR line.

## Switch / PLAY_SAFE
None: no game code changed, so there is nothing to switch.

## Owed
- PC row: one fz_host + fz_join run on the PC tree. On the PC, terrain_view:95 should not appear at all.
- Rebase on fec5a422: checked, the diff applies clean (cloud tree of main fec5a422).
