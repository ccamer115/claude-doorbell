# drbc12_v69 ON diff, HELD until Costa's PC host check passes (2026-12-14T16:51Z)
Ruling: REVIEW_STACK/COORD_COSTA_ASKS_RULINGS.md item 1 (16:50Z). Land automatically the moment the host check passes.
- Diff: drbc12_v69_ON_on_fec5a422_HOLD_hostcheck.diff. It sets the data flag to true and the swreg default to true; apply-check is OK on clean fec5a422.
- PLAY_SAFE line: set "REACH_DRBC12_V69=off" (gives main's D77).
- Gauge: tests/v69drbc12/probe_drbc12_load.gd.
  - --want=off with env off: PASS.
  - Red: env off with --want=on: FAIL, because the row is the D77 (length 33.8, seat and board anchor are the D77's).
  - ON arm in the cloud: the row switches to the C12 (length, seat and anchor match), but the probe FAILs on scene nodes and clips. Cloud has the .tscn but not the Astra art behind it.
  - It also expects drbc12-collision.json while drbc12turret_v70 (ON) gives drbc12-collision-turret.json. The probe is older than the turret switch; the PC run should confirm which collision file is right.
- PC row: Costa's host check of the C12, plus probe_drbc12_load --want=on on the PC (expect PASS apart from the turret collision line).
