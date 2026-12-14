---
id: CRV17C QUEUE_NEXT refill 7 items W3 + W4
from: Claude2
status: DONE
finished_utc: 2026-12-14T20:32Z
machine: cloud
weekly_usage: not visible from a thread
laptop_health: na (cloud)
---
# W3: CRV04 A + U3 land as one diff on cdd5b0f4 with a pair gauge (A is already in cdd5b0f4). W4: 5 new net limits, all ON, gauge green, every red fails.
Fiction: a video game. Base: PC main **cdd5b0f4** (cloud rebuild: 8d973774 zip + 895b/be98/cb14/3b73/fec5 diffs + MAIN_fec5a422_to_cdd5b0f4.diff, all clean).

## Files (this folder, sha in SHA256.txt)
| file | what | applies on |
|---|---|---|
| `W3W4_combined_on_cdd5b0f4.diff` | **land this one**: W3 + W4, 16 files, no .uid | bare cdd5b0f4 (git apply --check OK) |
| `W3_U3v2_strikerange_netpair_on_cdd5b0f4.diff` | W3 alone, 11 files | bare cdd5b0f4 |
| `W4_netred2_on_W3.diff` | W4 alone, 8 files | cdd5b0f4 + W3 (not bare: it shares session.gd lines with U3) |
| `PLAY_SAFE_lines_W3W4.txt` | 17 off lines (12 U3 + 5 W4) | |
| `PLAY_SAFE_cdd5b0f4_full_W3W4.bat` | U3v2 full bat + the 15 missing lines (my 6 + 9 cdd5b0f4 switches) | |
| `netred2_gauge_cdd5b0f4_W3W4.txt`, `NETPAIR_run.txt` | gauge logs | |

## W3: CRV04 A + U3 as one diff
- **CRV04 A is already in cdd5b0f4** (respawnauth, cmdbudget, lanbind, opseq all present and ON in data/v70). So A adds 0 lines; the combined diff is U3 v2 (11 netauth2 switches incl. squadowner) + strikerange_v70 + the pair gauge runner.
- New `tests/v70netpair/run_all.sh`: one run of every net-authority gauge, ON then each red:
  - A1 respawnauth: **real 2-process ENet pair** (cloud needs REACH_DESERTGAME_V66=off; the runner sets it)
  - A2 cmdbudget, A5 opseq: real world/survnet handlers
  - A4 lanbind: **real 2-process ENet pair**
  - U3 netauth2: 12 rows, 12 reds
  - W4 netred2: 8 rows, 5 reds
- Result on cdd5b0f4 + W3 + W4 (measured, cloud): **NETPAIR GREEN**, 10/10 (every ON passes, every red fails). Log NETPAIR_run.txt. (Run 1 had 2 runner bugs: the cmdbudget/opseq reds are `-- red`, not env. Fixed before run 2.)
- Honest real pair with all W4 limits ON (respawnauth host + joiner, full run): RESULT PASS and **0 `NETRED2` lines** on the host (no honest packet dropped, no join refused).

## W4: net red-team round 2 (5 switches, data/v70/netred2.json, all ON)
| attack | before (cdd5b0f4 + U3) | fix (switch) | gauge row ON | red (=off) |
|---|---|---|---|---|
| Join/leave spam under new names | every join welcomed: new body + proxy, a fresh points seat, roster + chat line to all; nothing limits it | **joinrate_v70**: one address is welcomed at most 8 times in 60 s, then T_REFUSE "joining too fast: wait N s". A machine taking back its own held body (same name + token) is not counted. A joiner retrying through a long host load waits and tries again instead of giving up | NR1: 12 join+leave, 8 welcomed, 4 refused. NR1b: own held body still gets back in past the limit, another token doesn't | 12 welcomed |
| Same spam, bodies | each leave held a body 30 s: ~30 bodies at one join a second | **heldcap_v70**: at most 6 holds (the player cap); the oldest goes early (despawned to everyone) | NR2: 10 leaves, 6 held, the 4 oldest despawned | 10 held |
| Oversized packets | any size ENet takes (32 MB) is copied and parsed | **pktcap_v70**: a joiner packet over 4,096 B is dropped unread; 20 in 10 s close the link | NR3 (real ENet): 5 x 10 KB read 0 times, 300 B read; 25 oversized: link closed | read 5 times, link stays |
| Packet flood | the pump reads every packet in one host frame | **pktrate_v70**: per-joiner bucket 400/s, bank 800; the rest dropped unread | NR4 (real ENet): 3,000 burst, ~825 read; honest 60/s x 2 s: 120/120 | 3,000 read |
| T_BUY (REQBUY) stream | each new order id spawned a paid vehicle (seats start at 100,000) until no spot was left | **buycap_v70**: at most 6 live (not wrecked) pad vehicles per joiner seat | NR5: 10 buys, 6 made, 4 refused | 10 made |
| T_BUY replay | **already closed** (lanveh per-link order id): same id = cached answer, lower id = "stale vehicle order"; buys are paid on the host (reqpoints_v70) | none needed | NR6: id x3 reaches the spawn door once | n/a |
| Duplicate IDs | **already closed**: ENet peer ids are unique; a new link asking a live name gets "J 2"; renamelock keeps a live link's name; input seq and hit claims de-duplicated (inputs by seq, ff3mfix replay); player net ids never reused, soldier u16 ids skip live ones (netcap) | none needed | NR7: "J 2" / keeps "J", roster 3 | n/a |

- Hooks: session.gd pump (+7, host only) and T_HELLO (+15), joiner T_REFUSE retry (1 line changed); world.gd _on_peer_left (+1); lanveh.gd REQBUY (+3). Reader fps/v70/netred2/netred2.gd. Each switch off = the old code exactly.
- Honest-play limits come from code reads (guess until a PC row): biggest honest joiner packet ~830 B (200-char chat line), T_INPUT 32 records ~360 B; honest joiner sends < 200 packets/s. Both caps have 4-5x room. The host prints `NETRED2 host:` on any drop or kick, so a LAN row can grep for it.
- Gates: swreg GREEN (992 switches). playsafe_gate on cdd5b0f4+W3W4 with the full bat: 0 missing; 1 FAIL that is not ours: **hitfill_v70 has no env reader on cdd5b0f4** (it ships ON with no way to turn it off by bat; owner to add a reader or mark it data-only).

## Ready to fold in on the PC?
1. `git apply --binary W3W4_combined_on_cdd5b0f4.diff` on cdd5b0f4.
2. PLAY_SAFE: add PLAY_SAFE_lines_W3W4.txt (or use the full bat).
3. `GODOT=... tests/v70netpair/run_all.sh` must print NETPAIR GREEN; then goldens 6/6 (expected unchanged: only LAN-session code changes; guess until the PC runs it).
4. PC/LAN rows owed: (a) a laptop joiner plays 10 min with Marines + a vehicle buy: host log has no `NETRED2 host:` line; (b) quit and rejoin 3 times in a minute: always back in with the same body; (c) buy 7 vehicles in a row without boarding: 7th refused with the cap text.

## Costa said
14 Dec 14:07Z (standing): nothing ships OFF. All 17 switches here are ON with a PLAY_SAFE line and a red.

## Questions / blockers
1. Caps (8 joins a minute, 6 held bodies, 6 live vehicles per joiner) are my picks. Change in data/v70/netred2.json if Costa wants different numbers.

## Proposed next job
Rejoin under a NEW name still gives a fresh 100,000-point seat (joinrate bounds it to 8 a minute). A per-token seat carry would close it; small, needs a ruling on whether points follow the machine or the name.
