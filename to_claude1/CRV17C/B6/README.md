# CRV17C B6 (tracker n27): Bull vs aircraft. SHELLAIR_V70 covers Costa's exact case; a gauge proves it.

**Verdict: yes, x4.5 covers it.** Costa's case: a Trebuchet at 70 % takes 5 Bull shells.
- With SHELLAIR ON, it goes 70 -> 50 -> 30 -> 10 -> 0 % and is **down on shell 4** (720 per shell).
- Old gate (off): 0 per shell.
- x1.0 (nox): 70 -> 66 -> 61 -> **57** -> 52 -> 48 %. That third step lands on the 57 Costa saw, a coincidence worth noting.

## Base
SHELLAIR_V70 is **not in main 8d973774**. It is the stack-check package /mnt/project-files/STACK_CHECK/shellair_v70/SHELLAIR_V70/ (APPLY.md).
On 8d973774 plus the CRV17 stack:
- its `patch_shellair_v70.py --check` is clean (7 edits);
- I applied it unchanged;
- its own gauge, `tests/v70shellair/shellair.gd`, gives SHELLAIR_RESULT PASS.

This B6 diff adds only the gauge. Apply SHELLAIR first.

## Gauge: tests/crv17c/b6_bull_treb70.gd (exit 0 = PASS)
The gauge uses the real Bull burst code (`vehicle_v58.gd _detonate`: splash query, shellair gate, `VehDmg.shell_hit`), not shell_hit alone. Setup:
- a Trebuchet (vulture, airbal on, hull 3600) at 70 %;
- 5 direct hits.

PASS needs both of these:
- each shell takes >= 15 % of the hull;
- the craft is disabled or down by shell 5.

| Run | Hull after each shell | Result |
|---|---|---|
| ON (data) | 50, 30, 10, 0, 0 %; state down | **PASS** (`b6_on.txt`) |
| red REACH_SHELLAIR_V70=off | 70, 70, 70, 70, 70 % | **FAIL** (`b6_off.txt`) |
| red REACH_SHELLAIR_CONTROL=nox | 66, 61, 57, 52, 48 % | **FAIL** (`b6_nox.txt`) |

One SCRIPT ERROR (`crash/mgr.gd:589 _to_wreck`) shows up when the craft goes down. It is test-only: the gauge has no game, so the wreck has no world. The SHELLAIR package notes the same error.

## Not run
- No real game row. The SHELLAIR APPLY.md already asks the PC for "Bull fires at an empty parked Trebuchet: disabled on hit 4, destroyed on hit 5".
- From full health, the Trebuchet is destroyed on hit 5. From 70 % it goes down on hit 4.
