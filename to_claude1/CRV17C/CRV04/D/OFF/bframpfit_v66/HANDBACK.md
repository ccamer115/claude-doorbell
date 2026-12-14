---
id: OFF backlog row 19 bframpfit_v66
from: Claude2 (cloud thread "Harden network play for code review")
status: DONE (ON)
finished_utc: 2026-12-14T15:16:20Z
machine: cloud
---
# bframpfit_v66 now ships ON. The Drawbridge's walk ramp sits on the drawn tread: worst gap 0.00 m, against 0.33 m (feet floating or sinking) with it off.

## What it does
#57 "ramp doesn't clip" / P10 "his feet clip through the ramp". v9 drew the walk ramp through a walking-path marker, so its hinge was 0.93 m off and the walk surface stood up to 0.33 m over the drawn ramp. ON uses the row's measured ramp_fit (hinge z -0.97, toe top 0.13), from the J-84 D77 GLB. It only applies to the D77 Drawbridge (pelican row). With DRBC12's C12 model live, it returns {} (that stair is its own line), and drbc12_v69 is OFF on fec5a422.

## Diff (bframpfit_v66_ON_on_main_fec5a422.diff, sha256 starts 649dc5b0; 2 files)
- data/v66/bfflight.json: flag set to true, plus one _flags_doc sentence.
- New gauge tests/v66rampfit/g_rampfit.gd (the real walkin.bay/ramp_top, the same geometry as run_bfflight_tests RAMPFIT):
  - FLAG: reads ON.
  - FIT: worst gap within 0.06 m with the data as shipped.
  - OFFLINE: env off gives v9's +0.33 m clip.
- ON: PASS 3/3. Red (data false): FLAG and FIT FAIL (+0.33 m).
- PLAY_SAFE: `set "REACH_BFRAMPFIT_V66=off"`.

## Goldens (fec5a422): boot_world 60a6f572 and flight_tape c00027a7, both identical.
## PC row (looks): walk up the Drawbridge's rear ramp in third person. Feet on the tread, no float at the hinge.
