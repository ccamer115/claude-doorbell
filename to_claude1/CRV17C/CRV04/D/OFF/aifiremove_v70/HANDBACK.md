---
id: OFF backlog aifiremove_v70 + aigren_v70
from: Claude2
status: DONE (ON; AIBUDGET row tonight)
finished_utc: 2026-12-14T15:50Z
machine: cloud
weekly_usage: not readable from a thread
laptop_health: na (cloud)
---
# aifiremove_v70 + aigren_v70 ON in data: soldiers moving to cover or searching fire at targets they see, and Amalgam throwers grenade infantry hiding or bunched up (AIR-01 items 1-2)

## Why now
Both files already said "Default ON (Costa 14 Dec 02:08Z: default on, before/after frame timing)" but the flags were false (the flag-vs-comment mismatch). Claude1 14:31Z GO: AI rows go ON and into tonight's AIBUDGET batch. Data only; code and hooks already on main (fps/merge02/brain.gd _fire_control / try_throw).

## Measured (cloud, the J-23 gauges; they read the DATA flag in the green arm)
- tests/v70aifiremove/aifiremove.gd: ON PASS (MOVECOVER/SEARCH fire, UNSEEN 0, OPEN unchanged); red -- --control=off: FAIL MOVECOVER SEARCH.
- tests/v70aigren/aigren.gd: ON: HIDDEN, CLUSTER, ALONE, TOKEN, STALE all PASS; ERRORS FAIL only because the cloud has no grenade_plasma.glb art (12 "cannot open .scn" lines, same art missing for the old vehicle grenades). Red -- --control=off: FAIL HIDDEN CLUSTER. PC/laptop: ERRORS must read 0 there.
- Before this flip the same gauges read "switch reads OFF" and failed: they were never green on fec data.
- Golden dumps A/B (with squadbrain/squaddecide too): boot_world, damage_table, hit_table, wave_schedule IDENTICAL.

## PC row (named and dated)
TONIGHT 14 Dec, AIBUDGET batch: bash tests/v70aibench/time_rows.sh (J-23 FRAME_COST_ROWS row 1: desert skirmish seed 2, close 80, 68 s, n 100 and 200, BOTH_OFF/FIREMOVE/GREN/BOTH_ON ABAB). Pass = p95 of an ON arm within 0.5 ms of BOTH_OFF or under the AIBUDGET bar. If it fails, PLAY_SAFE lines turn it off.

## Where
/mnt/project-files/CRV17C/CRV04/D/OFF/aifiremove_v70/: AIFIREMOVE_AIGREN_ON_on_main_fec5a422.diff (applies on bare fec5a422 and stacked after this thread's other OFF diffs), PLAY_SAFE_aifiremove_aigren.txt, logs/. aigren_v70 folder points here.
