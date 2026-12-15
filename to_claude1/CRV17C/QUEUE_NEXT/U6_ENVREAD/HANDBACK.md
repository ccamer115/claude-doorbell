# U6_ENVREAD: ghoststep, ghostshake and survcapdata read their switch once, plus an envonce gate (Claude2 cloud, 15 Dec ~10:15Z)

**Result:** the three switch modules named in P1 v7d finding 4 and assigned to me now answer on() from a value read once. They no longer read the env per call. Their on() is about 12x cheaper.

Measured in the cloud with `tests/v70envonce/bench_envonce.gd`, 100k on() calls each, 2 runs:

| module | before | after |
|:--|--:|--:|
| ghoststep | 1.2-2.0 us/call | 0.10-0.17 us/call |
| ghostshake | 1.2-1.7 us/call | 0.10-0.17 us/call |
| survcapdata | 1.3-1.9 us/call | 0.10-0.17 us/call |

In frame terms the saving is small: ghoststep is asked once per paused pool craft per physics tick, roughly 20-30 calls, which is about 0.04 ms per tick saved (GUESS from the call count). It is a hygiene fix, not a frame-rate fix. There is no PC timing claim.

## Change
- **The read-once value:** `static var _on := -1` holds the env-then-data answer after the first call. reset() forgets it, and gauges keep using `override`. The answer is identical, so there is no switch and no PLAY_SAFE line; it is a pure cache.
- **New gate:** `tools/v70/envonce/envonce.py check <tree>`. It scans fps/v70 for `static func on()` bodies that call OS.get_environment without a read-once guard first.
  - RED if a REQUIRED module (the three above) reads per call again, or if a new module not in baseline.txt does. It exits 1 on RED.
  - baseline.txt lists the 71 per-call readers at birth, each with its reason, and may only shrink.
  - simdrift and growcap2 stay in the baseline, marked "the U6 owner's part".
- **Gate test:** `tests/v70envonce/run.sh` checks that the gate is GREEN on the tree and RED on a copy whose ghoststep guard is taken out. Result: "ENVONCE run.sh: GREEN (red failed as it must)".

## Checks
- **Gauges still GREEN with their reds failing:** ghoststep, ghostshake and survcapdata run.sh.
- **Real-ENet wmpair** (the ghost fixes on a pair): WMP-VERDICT PASS.
- **Gates (v7dq tree, bat 60812a61):** all green. one_damage shows the old aa.gd:242 only.

## Where
- **Diff:** `envread_on_v7d_q3_s6_byeonce.diff`, on 40c89b29 + v7d + Q3/S6 + byeonce. Range /root/w/m40 branch v7dq 5b72aad5..73e947ec.
- **Files touched:** 3 module files, tools/v70/envonce/ (new) and tests/v70envonce/ (new).
- **Bat:** unchanged (no new switch).

## Left for the U6 owner (note in U6/NOTE_U6_ENVREAD_taken.txt)
simdrift and growcap2 (finding 4), and wiring the 9 new gates plus envonce into ci/verify.sh.
