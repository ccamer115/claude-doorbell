# U4 seat and claim races: 3 peers in one tick (Claude2 cloud, 14 Dec, 18:54Z)
Base: REVIEW_STACK on fec5a422 (stack commit 3c7c3623). Local tree ~/w/stk, commit 9b4338f5. Fiction: a video game.

## Result
No double seat and no lost claim on any live seat path of the stack. Nothing in the seat code needed a fix, so U4 adds no seat switch.
The race logs showed one side bug, fixed behind its own switch: **c12safe_v70** (ON, PLAY_SAFE line below).

## What was raced (scripted, same frame, through the host's real handlers)
Gauge 1, `tests/v70u4race/run.sh` (one survival LAN host, joiners 2 and 3 added as real world remotes, claims fed into `vehnet._on_packet` T_VSEAT, host claims through `possession.enter` / `doorseat.take`):
| row | race | ON |
|---|---|---|
| R1 (x2 orders) | 2 joiners + host on one driver seat | PASS, first claim wins, loser refused |
| R2 | one joiner claims 2 vehicles | PASS ("already seated") |
| R3 | gun-chair claims (survnet kind 1) from both joiners | PASS: refused "no such gun", nothing held |
| R9 | respawn release + new claim + stale claim, one frame | PASS |
| R10 | dead joiner's in-flight claim (copy moved to respawn) | PASS (refused, too far) |
| R11 | 2 joiners on one door row + driver claim | PASS (one rider, pilot separate) |
| R12 | seat swap (seatrole op 3) + leave + other claim, one frame | PASS |
| R13 (x2 orders) | host and joiner on the same door row | PASS (one of them) |
SUM pass=10 fail=0 skip=5. The 5 skips are gun-chair rows (R4-R8): the stack has no gun chairs (SurvBaseGuns node removed, survnet_noguns_v70; host stations in survival = 0). Written exemption: survnet's chair checks are per slot only (one joiner could hold a chair and a vehicle, two chairs, and release_peer does not free chairs). That path cannot run on this stack. If gun chairs ever come back, it needs a one-seat-per-peer check first.

Gauge 2, `tests/v70u4race/race3.sh`: real ENet on 127.0.0.1, host + joiners A and B. Every 15 s the host parks a vehicle between the joiners and all three call possession.enter in their first frame past the same host-clock mark (the host sits out every third cycle). race3.py checks each cycle: exactly one machine believes it sits, the host's holder matches it, and no joiner body is parked without a seat.
- ON: **6/6 PASS** (holders RaceB, RaceB, host, RaceB, host, host; losers refused "seat taken" and on foot). Log race3_on.txt.
- Red `RC_RED=noseatcheck` (vehnet gauge control, host seat check off): **0/6**, 2-3 machines seated at once, ghost bodies. Log race3_red.txt.
Gauge 1 red `SR_RED=noseatcheck`: R1 x2 + R10 FAIL (ghost seats, dead joiner seated).

## Side find: c12safe_v70 (02 diff)
`drbc12.is_c12` read `String(c.get("actor_id"))`. The base rover (fps/actors/rover/controller.gd) has no actor_id, so it threw "Nonexistent 'String' constructor" (drbc12.gd:350) on every frame a player sat in the rover (aim_v58 calls pit(seat) per frame). That was 1,811 errors on the host in one 3.5 min race run. The caller read null as false, so play looked the same. The fix uses a null-safe `str()` read behind the switch. This is independent of the HELD drbc12_v69 flip: is_c12 runs with drbc12_v69 off as well.
- Gauge `tests/v70c12safe/run.sh`: ON 0 errors, answers rover false / C12 true / plain Pelican false / null false = PASS. Red `REACH_C12SAFE_V70=off`: 600 errors, FAIL.
- Goldens A/B (data flag on vs off, cloud dumps): 6/6 identical (flight_tape, soldier_trace, boot_world, damage_table, hit_table, wave_schedule).
- swreg check GREEN (entry added).
- **PLAY_SAFE line:** `set REACH_C12SAFE_V70=off`

## Files
- 01_U4_race_gauges_tests_only_on_REVIEW_STACK.diff (sha256 7c29fd2a): tests only.
- 02_c12safe_v70_on_REVIEW_STACK.diff (sha256 69c4a008): the switch.
- Both apply clean on 3c7c3623 (git apply --check).

## Owed (PC)
- Run race3.sh with a real joiner on the laptop: cloud placeholder vehicles have no seat nodes, so the seat role is driver only.
- The c12safe frame row: drive the rover for 60 s and count errors on PC (expect 0).

## Rebase on main cdd5b0f4 (19:30Z)
03_c12safe_v70_on_main_cdd5b0f4.diff (sha256 73dc6a13). It applied on cdd5b0f4 with one hand merge: the swreg entry was re-added by parse and dump; swreg check is GREEN. On cdd5b0f4 the gauge PASSES (0 errors), the red FAILS (600), and goldens A/B are 6/6 identical. Tree ~/w/cdd.
