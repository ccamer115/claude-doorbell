# Crossbow swap ON diff (ffx02_crossbow_merge_v66 + ffx02_crossbow_fx_v66), HELD until PC row CROSSBOW_SWAP_LOOK passes (2026-12-14T16:52Z)
Ruling: REVIEW_STACK/COORD_COSTA_ASKS_RULINGS.md item 2 (16:50Z). Land automatically when the PC row passes (Tue 15 Dec by 14:00Z, steps in HANDBACK.md).
- Diff: crossbow_swap_ON_on_fec5a422_HOLD_CROSSBOW_SWAP_LOOK.diff. It sets both data flags and both swreg defaults to true, and adds the gauge tests/v70crossbowswap/g_crossbow.gd. apply-check is OK on clean fec5a422.
- PLAY_SAFE lines: set "REACH_FFX02_CROSSBOW_MERGE_V66=off" and set "REACH_FFX02_CROSSBOW_FX_V66=off".
- Gauge results:
  - ON (cloud): CB-1 MODEL PASS (the merged Crossbow scene), CB-2 FXROW PASS (propulsion row).
  - CB-3 SCENE FAILs in the cloud: the anchor parents AIRFRAME/NACELLE_L/NACELLE_R are missing, because the cloud lacks the art behind the .tscn. The PC run must show CB-3 PASS before landing.
  - Red (both env off): CB-1 and CB-2 FAIL.
