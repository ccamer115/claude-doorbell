# CRV17C F1: the survival cap and starved waves. Part refuted, one real hole fixed.

## How to apply
Base: 8d973774 plus CRV17 `00_switches`.
- `crv17c_f1_stalecap.diff` covers surv.gd and the gauge. It applies on that base.
- `crv17c_f1_crv17json_doc.diff` is the data row. Apply it after CRV17B 13, E2 and E7. Without it the switch is still ON (crv.gd defaults to true).

**Switch:** `crv17c_f1_stalecap`, ON. `REACH_CRV17C_F1_STALECAP=off` gives the old count and is the red.

## Diagnosis
- **Refuted as a bug: "the cap counts enemies only and holds a ship at 76 + 8 > 80".** That is the documented design.
  `_doc_cap` in survival_waves.json says: "A ship whose load would pass the cap holds at the Spire until room frees up". Claude1 set 80, and 40 on the laptop, from the PC p95 rows.
  Reaching 200 live soldiers is a perf and data call (the PC SURV-PEAK row), not a code fix. I left cap_alive alone.
- **Real hole (code read, then reproduced below):** nothing ever drops a live Amalgam soldier from the count.
  A squad wedged on terrain, or left far from the fight, holds its cap slots for the rest of the run, so later ships can hold at the Spire for good.
  There is no stuck, idle or cull rule anywhere in fps/v67/survival.

## Fix (ON)
`_count_alive` no longer counts a live Amalgam soldier who meets all three of these:
- he has moved less than 3 m in 90 s of run clock;
- he is more than 250 m from every player (the host's player and every joiner body);
- at most 20 soldiers are left out this way (`stale_max`).

The 20 limit keeps the live total within cap + 20, for perf. Such a soldier still lives and fights if anyone comes near.

All four numbers can be overridden in survival_waves.json `values`: stale_s, stale_move_m, stale_far_m, stale_max.
The first time each new peak is reached, the log gets one line: "SURVIVAL m:ss N stuck soldier(s) far from every player no longer hold the waves".

## Gauge: tests/crv17c/f1_stalecap.gd (exit 0 = PASS)
This is Astra's case, through the real `_count_alive`, over 120 s of run clock:
- 76 Amalgam alive;
- 40 of them wedged 600 m away;
- 30 walking far away;
- 6 standing still 60 m from the player;
- a ship of 8, cap 80.

| Run | Alive counted | Ship of 8 |
|---|---|---|
| ON | 56 (20 stale) | launches, **PASS** (`f1_on.txt`) |
| red off | 76 | HOLDS, **FAIL** (`f1_red_off.txt`) |

Golden wave_schedule: the dump is the same ON and OFF. It is a plan-only golden that never calls _count_alive.

## Not run / GUESS
- No full survival run with a real wedged squad: the cloud has no terrain or art. How often squads wedge in real play is unmeasured.
- The thresholds (90 s / 3 m / 250 m / 20) are GUESSES, for Claude1/Costa to tune.
- A squad ordered to HOLD far from every player for 90 s also counts as stale. It still fights; the only change is one more ship.
