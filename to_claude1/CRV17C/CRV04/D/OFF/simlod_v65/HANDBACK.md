# OFF row simlod_v65: arm REMOVED (2026-12-14T16:04:50Z, cloud, base PC main fec5a422). Claude1 ruling 15:58Z: remove, reason = failing SIMLOD-BIAS.
Reason (its own data): every soldier and crewed vehicle farther than 80 m from every player thought 3x less often; SIMLOD-BIAS over 10 seeds, everyone far vs off: Covenant alive +2.2 (band 1.98). Slower far thinking favoured the attacked side = a balance change, not a perf trade. It shipped OFF since V65.

## Diff simlod_REMOVE_on_fec5a422.diff (12 files, git apply --check clean)
- fps/merge02/brain.gd: SimLodV65 const + the think hook line removed (think_t stays 1/think_hz, then farthink as before).
- fps/v58/crew_v58.gd: const removed; crew think timer = float(cv("think_s", 0.25)) (the exact OFF value).
- fps/v65/lod/simlod.gd (+uid) deleted; fps/v65/lod/loader.gd: on() (= simlod flag) and its doc line removed (no other caller; meshlod uses flag("meshlod_v65")).
- data/v65/lod/lod.json: flag, _simlod doc and r_m/hysteresis_m/think_mult/include_foot removed; _comment says why. meshlod_v65 untouched (ON).
- data/v70/swreg.json entry removed; tests/operational/test_old_model.gd key list = meshlod_v65 only.
- ci/verify.sh: SIMLOD-SAME + SIMLOD-SAME-DESYNC rows and the SIMLOD-BIAS note removed (tests/v65/lod/simlod_rec.gd + simlod_same.py deleted). bash -n OK.
- Left alone: tools/fold_j96_v66.py and tools/patch_crew76_v67.py (old one-shot fold tools that quote the removed line as a needle; not run by CI).

## Checks (cloud)
- Missing-flag default: fps/v65/lod/loader.gd defaults a missing flag to OFF, and no code reads simlod any more: REACH_SIMLOD_V65=on after removal changes nothing.
- fight_harness (R23 hangar, seed 1, 40 s, 22 soldiers): AI log byte-identical to base fec5a422, both plain and with REACH_SIMLOD_V65=on. No new script errors (only the stand-in art errors base has).
- No PLAY_SAFE line (nothing left to switch). The 6f thread can drop REACH_SIMLOD_V65 from any bat that sets it.
