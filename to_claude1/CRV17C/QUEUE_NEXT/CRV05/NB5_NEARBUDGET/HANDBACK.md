---
id: CRV-05 NEXT10B #5 nearbudget (desfar.gd:52 near tier on a LAN host)
from: Claude2
status: DONE (PC frame row owed)
finished_utc: 2026-12-15T02:12Z
machine: cloud
weekly_usage: not readable from a thread
laptop_health: na
---
# nearbudget_v70 (ON): on a LAN host the near-rate soldiers are capped at 120 in all, split over the players (nearest kept), so dispersed players no longer multiply the host's soldier steps

## Finding
desfar steps a soldier every 2nd director tick when he is within far_soldier_m (300 m) of ANY player, else every 6th (desfarall_v70).
With players spread out, every player's ring is full rate, so the full-rate set grows with player count: 8 players x 40 = 320 soldiers at the near rate.

## What was done
nearbudget_v70 (default ON; data/v70/nearbudget.json: near_budget 120, per_player_min 12, mid_div 4, refresh_ticks 10; reader fps/v70/nearbudget/nearbudget.gd; env REACH_NEARBUDGET_V70=off).
- Applies only on a LAN host with at least one other player (desfar's \_fc_oth not empty).
- Every 10 director ticks, each player's near ring is sorted by distance, ties broken by spawn order. If the union is over budget, each player keeps his nearest floor(120 / players) at the 2-tick rate; the rest of the rings step every 4th tick (a mid tier between near 2 and far 6).
- Under budget, or the host alone, the old rule applies exactly.
- Hook: one elif in desfar.steps_cached, the desfarcache path, which is ON in data.

## Checks (cloud, real desfar.steps + desfarall with a stand-in LAN host world; 8 players 1.3 km apart, 600 ticks)
| row | ON | red env REACH_NEARBUDGET_V70=off |
|---|---|---|
| NB-CAP near-rate soldiers per 10-tick window (measured from the steps) | 120 (budget 120) ok | **320 FAIL** (rc 1) |
| NB-NEAREST each player's nearest 15 at the near rate | 0 missing | (n/a, all near) |
| NB-UNDER 80 near soldiers: step ticks identical to off | identical | identical |
| NB-SOLO host alone with 320: identical to off (single player, goldens) | identical | identical |
| NB-TIME stepped time per soldier = 600 ticks +- one step | 0 off | 0 off |
Host step cost (measured): 6,600 vs 9,600 soldier steps a second (-31 %) in the 8 x 40 case. The refresh costs up to ~1.0 ms (cloud) once every 10 ticks.
tests/v70desfarall still PASSes. Gates: swreg, dupkeys, warnscan, v70hdr GREEN. playsafe_gate: nearbudget OK; the only RED is the known hitfill gap (fixed by C2_NEXT10/hitfill_gate 43e3fa21).
Single-player goldens: the path is untouched without another player (NB-SOLO byte-identical step ticks); not re-run.

## PC rows owed (Costa 02:08Z frame rule)
LAN host frame ms with 4+ dispersed players, ON vs off. Expected: fewer soldier ticks; refresh 1 ms every 10 ticks.
AI feel check: soldiers 150-300 m from a player in a crowded fight think at 15 Hz instead of 30 Hz.

## Where it is
/mnt/project-files/CRV17C/QUEUE_NEXT/CRV05/NB5_NEARBUDGET/
- NB5_nearbudget_v70_on_11273cdc_v6.diff (751ac15e)
- NB5_nearbudget_v70_code_only_no_swreg.diff (d1e06191) + swreg_entry_nearbudget_v70.json (9e086079): use these. The code applies clean after NEXT10 + G8 + G9. Merge the swreg entry by key.
- PLAY_SAFE_add_NB5.txt; logs/.
Files: fps/v66/desert/desfar.gd, fps/v70/nearbudget/, fps/v70/desfarall/desfarall.gd (generated header test line only), data/v70/nearbudget.json, data/v70/swreg.json, tests/v70nearbudget/.
