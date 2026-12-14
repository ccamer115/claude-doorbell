# OFF row crashbake_v66: ON in data (2026-12-14T16:13:59Z, cloud, base PC main fec5a422)
Diff crashbake_ON_on_fec5a422.diff: data/v66/crash.json crashbake_v66 true (1 line). git apply --check clean.

## What ON does
Costa 27 Nov 23:01Z: "do a physics simulation ... just to see how this would bounce realistically, then just copy the results". A craft that crashes plays back the nearest offline-baked rigid-body clip (data/v66/crash_bake/<craft>.json: turned to its heading, mirrored for bank, height following the ground) instead of the scripted skid and tumble. No physics runs in the game (Rule 4 kept). Same seed, same clip. Only the Vulture (Trebuchet, actor id "vulture") has a bake file: 128 hard + 128 sand clips. Every other craft keeps the scripted skid. hoverdrop_v67: a hit slower than every baked clip plays none. The pre-warm in mgr.gd also cuts the first AirDmg.disable (lane measured 310 ms -> 0.1 ms).

## Checks (cloud)
- tests/v66/crash/test_crash.gd --arm=bake: BAKE-FILE PASS (128+128 clips), BAKE-PLAYS PASS (50.0 m, rolled 90 deg) -> CRASH-BAKE PASS.
- Red --control=nobake: BAKE-PLAYS FAIL (151.9 m, rolled 0 deg).
- Flag read: data true -> true; REACH_CRASHBAKE_V66=off -> false.
- momentum and flare arms: the same FAIL lists ON and env-off (the cloud tree lacks the craft art), so not judged here.

## PLAY_SAFE (sent to the 6f thread)
set "REACH_CRASHBAKE_V66=off"

## Deciding PC rows (owed, dated)
- PC Tue 15 Dec slot: tests/v66/crash/pattern_desert.gd (Trebuchet on the desert, bake on vs off) and test_crash bake + momentum arms on the real art. Plus one look clip of a Trebuchet belly-in for Costa (visible change: the wreck slides and rolls like the baked physics). Turn back only if the clip looks wrong to Costa or pattern_desert goes red.
