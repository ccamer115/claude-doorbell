---
id: Z3 (refill 10) part 1
from: Claude2
status: PARTIAL (beetlelines + survadmit DONE; MON_1 extra splits in progress)
finished_utc: 2026-12-14T21:06Z
machine: cloud
weekly_usage: not readable from a thread
laptop_health: na (cloud)
---
# Open MON / CRV-04 jobs: 41 of 44 switches already ON in e7219965; beetlelines closed (gate), survadmit ON frame-neutral

Base: PC main e7219965 (8d973774 zip + chain to cdd5b0f4 + MAIN_cdd5b0f4_to_e7219965.diff.gz). Fiction: a video game.

## Open-job list (checked in e7219965 data)
- ON in main: MON_1 flyinflags hudcache (+dupkeys/batenv/backups gates); MON_2 joinhit killcredit netcap friendline hostlost beaconpick inputkeep;
  MON_3 desfarall rockall joinspawn loadgate2; MON_4 bisoncam tortfix padspawn hawkfix mothfx trebfans(g19fix) engoffsand drbc12pit;
  MON_5 rampwall padseam stormvol rockcell hoverground; CRV04 A/B/C all; CRV04 D register + fold batches 1-4.
- Open, cloud (this thread): beetlelines (MON_5 extra), survadmit_v70 (MON_3, was OFF), MON_1 extra splits (brain/wave/motion never landed).
- Laptop/PC only: raybudget 64/128/256 rows, MON_2 pair timing, stormvol/rockcell timing, J-29 ABAB, survadmit total_max 200 frame row.
- CRV04 D remaining fold/arm retires: OFF_BACKLOG owner (6f thread).

## 1 beetlelines (no switch; gate) - beetlelines/Z3_beetlelines_gate_on_e7219965.diff
Diagnosis: the 33 rocks in survival Beetle swaths (12 places) are all dfb_rock_boulder_sail_R1, 3.0 m mesh (2.5 m top), at most 5 per place.
beetlewalk_v70 (ON in e7219965) lets the Beetle's feet stand on boulders <= 3.0 m and its course test crosses rows of 9. So no re-aim is needed;
re-aiming would also be undone by movenoise's +-28 deg wander. Added the BW-1 gate instead:
`python3 tools/v70mon5/beetle_lines.py <tree> <out.json> --check` GREEN (33 rocks, all <= 3.0 m, <= 9/place);
red 1: REACH_BEETLEWALK_V70=off -> RED exit 1; red 2: a 6.9 m outcrop placed at place 1 -> RED exit 1. Logs beetlelines/*.txt.

## 2 survadmit_v70 ON, frame-neutral - survadmit/Z3_survadmit_on_e7219965.diff (3 files)
NO-OFF rule: it sat OFF waiting on a PC frame row because total_max 200 lets ~48 more Amalgam live (peak 188 vs 140).
Now: data ON, total_max 140 = the old rule's own top (cap 80 + 60 Marines), so never more soldiers alive than today; ships stop stalling at the Spire whenever Marines have died. 200 stays the PC row's one-number call (values._doc_total_max_200). Laptop 100 unchanged (<= its old top 104). swreg default true.
Gauge tests/v70survadmit/survadmit.gd (data default): AIRHOLD/GROUND/CEILING/LAPTOP PASS, RUN 30 Marines peak 134 (old 110) PASS, new FRAMEBOUND 60 Marines peak 140 <= 140 PASS -> RESULT PASS rc 0.
Red env off: AIRHOLD FAIL, RUN peak 110 FAIL -> rc 1. Red FRAMEBOUND (total_max 200): peak 188 FAIL. PLAY_SAFE line already present (v3 PLAY_SAFE_e7219965_full.bat:406).
swreg GREEN, dupkeys GREEN, --import 0 parse errors. Golden not run (survival launch path only; goldens don't run survival).
PC row (unchanged): survival host ON vs off at total_max 140 and 200, fps p50/p99 + peak live.

## Combined: Z3_beetlelines_survadmit_on_e7219965.diff (5 files), git apply --check clean on e7219965. SHA256.txt.
