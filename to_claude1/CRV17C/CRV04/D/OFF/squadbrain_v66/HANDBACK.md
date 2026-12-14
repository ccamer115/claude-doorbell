---
id: OFF backlog squadbrain_v66 + squaddecide_v66
from: Claude2
status: DONE (ON; AIBUDGET row tonight)
finished_utc: 2026-12-14T15:50Z
machine: cloud
weekly_usage: not readable from a thread
laptop_health: na (cloud)
---
# squadbrain_v66 + squaddecide_v66 ON in data: each squad shares its sightings and spreads its fire (about 2 shooters a target); squaddecide lets the squad brain pick each member's target once soldierstore_v66 is on

## What it changes
data/v66/brains.json both flags true; swreg default true, owner Claude2. brainthreads_v66 (the C++ brain pool these need) is already folded ON. squaddecide_v66 needs soldierstore_v66 too (fps/v66/brains/brains.gd decide_on), which the C++ thread owns: until that row is ON, squaddecide is inert (measured: decide_on false). tests/v66desert/des_skirmish.gd gains one readout line ("DESKIRMISH brains: ..."), the squad brain's own counters.

## Measured (cloud, desert skirmish seed 2, n 100, close 80; nav baked on the cloud's flat stand-in ground)
- 20 s, data ON: squadbrain true, squad_learned 6,278, squad_used 8,478. Red REACH_SQUADBRAIN_V66=off: all 0. (gauge = the counters; red reads 0)
- 40 s, off vs on: off 50 kills / 1,703 shots, on 43 kills / 1,282 shots (fewer shots: fire is spread, not piled). No new script errors (both arms only the cloud's missing FX/grenade art). Frame readout (shared CPU, not a timing): mean 16.6 vs 13.4 ms.
- With squadbrain + squaddecide + soldierstore all on: runs clean, 52 kills / 1,598 shots, mean 10.2 ms (readout).
- DESWALK-PROGRESS reads FAIL in every arm (5-7 squads short of the target in the cloud), so it's not caused by this flip.
- Golden dumps A/B: boot_world, damage_table, hit_table, wave_schedule IDENTICAL.

## PC row (named and dated)
TONIGHT 14 Dec, AIBUDGET batch: 100-soldier AIBUDGET row, REACH_SQUADBRAIN_V66=on vs off (and with REACH_SOLDIERSTORE_V66=on for squaddecide). The fight changes (fewer, spread shots), so Costa's feel check rides on the same row. If it fails, PLAY_SAFE lines turn it off.

## Where
/mnt/project-files/CRV17C/CRV04/D/OFF/squadbrain_v66/: SQUADBRAIN_SQUADDECIDE_ON_on_main_fec5a422.diff (applies on bare fec5a422 and stacked), PLAY_SAFE_squadbrain_squaddecide.txt, logs/. squaddecide_v66 folder points here.
