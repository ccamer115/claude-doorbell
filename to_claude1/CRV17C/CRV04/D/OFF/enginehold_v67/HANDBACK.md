---
id: OFF backlog row 42 enginehold_v67
from: Claude2
status: DONE (ON) with a cloud-rig gap on one half of the gauge
finished_utc: 2026-12-14T14:48Z
machine: cloud
weekly_usage: not readable from a thread
laptop_health: na (cloud)
---
# enginehold_v67 ON: the Crossbow's engine sound no longer revs fast/slow on the pad while lift is held (#109)

## What it changes
fps/actors/dropship/controller.gd:565: with lift held on the ground the engine load counts as demand instead of dropping to 0.10 every time 'landed' flips. load_value is read ONLY by fps/systems/audio.gd:247 (the engine voice spool): no flight, physics or damage effect. Diff: data flag true + swreg entry (default true, owner Claude2).

## Measured (tests/v67s4_fix/probe_enginehold.gd, desert row, real Falcon glb)
- ON (env and data): 1 engine-load jump > 0.25 in 240 frames on the pad (bar <= 1): PASS for the sound half.
- Red REACH_ENGINEHOLD_V67=off: 3 jumps: FAIL as intended.
- Both arms: "climbed 0.0 m" -> the probe's climb half FAILS in cloud on BOTH arms: the Falcon's body never leaves y 0 (239 "body->get_space() is null" errors: the cloud desert rig has no ground body under the parked craft; velocity rises to 6.3 m/s but position stays). Not caused by the switch (OFF identical). PC/laptop row owed for the climb half: same command, expect climbed > 2 m both arms.

## Where
/mnt/project-files/CRV17C/CRV04/D/OFF/enginehold_v67/: ENGINEHOLD_ON_on_main_fec5a422.diff (applies clean on fec5a422), PLAY_SAFE_enginehold.txt (set "REACH_ENGINEHOLD_V67=off"), logs/ (env_on, env_off_red, data_on).
