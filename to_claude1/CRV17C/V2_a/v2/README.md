# V2_a v2: inputbudget_v70 with wall-time credit (fixes CC1 HIGH 1). Monday item, not for the cut.

Delivered 13 Dec 2026 20:33Z (cloud). **This replaces V2_a v1.** The switch name, env var and PLAY_SAFE line are unchanged: `set "REACH_INPUTBUDGET_V70=off"`.

## What changed from v1
- **v1 bug (CC1 HIGH 1):** a joiner earned 1 input credit per HOST tick. stepcap_v67 caps physics at 2 steps a frame, so a host frame over 33 ms loses ticks while the joiner still sends 60 inputs a second.
  - At 45-50 ticks/s, the host dropped 134-208 legit inputs per 15 s and the backlog stayed pinned at 183 ms (rubber-banding).
  - A single 300 ms spike left the joiner 100 ms behind for the rest of the match.
- **v2:** credit is earned by WALL time (elapsed ms x physics_ticks_per_second), and bank_ticks goes from 6 to 12 (equal to the queue's own 12-input cut). `allow()` takes an optional `now_ms` for gauges.
- **Files:** fps/v70/inputbudget/inputbudget.gd and data/v70/inputbudget.json. The world.gd hook is the same as v1.

## Gates (cloud)
**Legit rows, tests/v70cc1/cc1_legit.gd** (real allow/spent inside a mirror of the world.gd tick loop):

| row | v1 | v2 |
|---|---|---|
| A1 steady 60/60 | OK | OK |
| A2 100 ms spike | OK | OK |
| A3 300 ms spike | backlog 6 forever | drains to 0 |
| A4 host 50 ticks/s | 134 dropped | 0 dropped |
| A5 host 45 ticks/s | 208 dropped | 0 dropped |
| Ax cheat (4 a tick) | held to 60/s | held to 61/s |
| red (env off) | cheat 239/s | cheat 239/s (seen failing) |

**P5 pair** (real 2-process ENet, the Monday tree + v2 a+b, SURVIVAL_JOIN env, flat stand-in heights; the 3 pairs ran at once, so host frames were slow):

| row | v2 ON | red `REACH_INPUTBUDGET_V70=off` |
|---|---|---|
| move_legit | 10.5 m/s | 10.7 m/s |
| speed_input | **blocked: 13.4 m/s (x1.3)** | **open: 34.9 m/s (x3.3)** |

- v1 read x1.0 on this row; v2 reads x1.3. The p5_table verdict is still "blocked" (it reads "open" above x1.5).
- **Why x1.3 (my reading, not measured):** the row takes the TOP ground speed. With a full 12-credit bank, a cheater gets a short 4-a-tick burst before falling back to 60 inputs/s, and on a contended host each slow frame legitimately pays out more credit.
- **The sustained rate is capped at the legit 60 inputs/s.** cc1_legit row Ax gives 61/s over 15 s.

## Apply
- inputbudget_v70_v2_on_v3_main895.diff: the whole switch, the same base as v1. Clean on v3+main895, in either order with V2_b v2.
- V2_a_v2_delta_on_monday.diff: v1 -> v2 only, for a tree that already has V2 v1. Clean on Monday + V2 (MONDAY_STACK + V2_c/d/e + V2_a+b v1).
- V2_a_plus_b_v2_combined.diff: a+b v2 on v3+main895, clean.
- On the Monday stack (M4 rewrote ri_respawnsync.gd), use `git apply -3`, as with v1. The result is byte-identical to the gated tree (checked file by file).
- V2_ab_v2_gauge_cc1_legit.diff: the gauge (tests/v70cc1/, tests only).

## Owed
A LAN row on real Wi-Fi: sprint 30 s on a joiner while the host plays a desert fight. Expect no snap-backs, and `starved`/`caught_up` similar ON vs off.
