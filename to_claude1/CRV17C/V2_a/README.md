# V2 (a): on-foot speed hack (P5 row 10), switch inputbudget_v70, ON in data (Monday)

Delivered 13 Dec 2026 19:33Z (cloud). The diff sits on top of v3 (61f92b37) + main 895bbfae and does not touch the cut stack. It also applies clean on the cut test tree (v3 + main + N1 + J8 + M4).

## Cause
The host runs each joiner's queued inputs once per tick, one input = one tick of the body. To let a late packet catch up, it runs up to 4 a tick (`world.gd`, joiner loop). Nothing ties that to wall time, so a joiner that sends 4 in-order sprint inputs every tick has its body ticked 4 times a tick.

## Fix
- Each joiner earns 1 input credit per host tick, banked up to `bank_ticks` (6, about 100 ms at 60 Hz).
- A tick runs at most min(4, credit) inputs and spends what it ran.
- **Legit joiner:** it sends 1 input a tick, so a late packet of up to 6 ticks still catches up at once.
- **4-a-tick sender:** it is held to 1 a tick. Its extra inputs pile into the queue, and the existing 12-input cut drops the oldest.
- **Off:** exactly the old cap of 4.
- **Files:** data `data/v70/inputbudget.json` (`flags.inputbudget_v70` true); reader `fps/v70/inputbudget/inputbudget.gd`; hook `fps/v67/net/world.gd` (3 lines). Env `REACH_INPUTBUDGET_V70=on|off` wins.

## Gauge (P5 cheater, real 2-process ENet pair, cloud)
Run: `P5_ONLY=move_legit,speed_input GODOT=<godot> tests/v70redteam/p5_pair.sh <label> <port>`, then `p5_table.py logs/<label>_host.txt`. The P5 tests diff `CRV17C/P5/P5_redteam_tests_only_on_cut.diff` applies on v3+main too.

| row | ON (data default) | red `REACH_INPUTBUDGET_V70=off` |
|---|---|---|
| move_legit (1 input a tick) | 10.0 m/s | 10.6 m/s |
| speed_input (4 inputs a tick) | **blocked: 10.2 m/s (x1.0)** | **open: 38.4 m/s (x3.6)** (gauge seen failing) |

With both V2 fixes on (final tree), the speed_input row is blocked at 10.5 vs 9.3 legit (x1.1).

Logs are in `logs/`. The runs used `tests/v70redteam/p5_table.py`; its verdict for this row is "open" above x1.5.

## PLAY_SAFE line
`set "REACH_INPUTBUDGET_V70=off"`

## Not measured
- **Lag and jitter:** a real lossy or jittery link (the J8 netloss hook is on the Monday stack). A LAN row is owed: joiner on Wi-Fi, sprint 30 s, then compare the host's per-joiner `starved`/`caught_up` counts and any snap-backs, ON vs off.
- **bank_ticks = 6 is a guess.** If LAN players see rubber-banding after a hitch, raise it to 12, which matches the queue cut.

## Files
- inputbudget_v70_on_v3_main895.diff (on its own)
- V2_a_plus_b_combined.diff (a+b, the tested tree)
- logs/
- SHA256.txt

The a and b diffs apply in either order.
