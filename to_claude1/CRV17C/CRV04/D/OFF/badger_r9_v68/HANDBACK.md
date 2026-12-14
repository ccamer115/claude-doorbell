# OFF row badger_r9_v68: ON, now binding Badger R10 (2026-12-14T15:00:40Z, cloud, base PC main fec5a422)
Rule: Costa 14:07Z "nothing ships OFF". R10 LOCKED by Costa 8 Dec 08:18Z and replaces R9, so turning the switch ON with R9 would ship a superseded model. The switch keeps its name (bats, swreg, put-back row in tests/operational/test_old_model.gd:268 still match); the data now points at R10.

## Change (diff badger_r9_v68_ON_R10_on_fec5a422.diff, 8 files, git apply --check clean on fec5a422)
- data/v68/badger.json: flag true; dir badger_r10_2026-12-08/, model SP42_Badger_R10_retract.glb (sha f7110220...), R10 driving/locked collision, tris 74,098.
- Lock times MEASURED from the R10 glb clip (tests/v68badger/clipstill.gd): still frames 90-108 -> lock_s 3.0, unlock_from_s 3.6, unlock_to_s 6.6. Same tool gives R9 78-120 (2.6-4.0 s), matching R9's data, so the measure is right.
- tests/cobralock/probe_cobra.gd: BADGER-MODEL row reads the model name from data (was hard-coded R9).
- 5 .import files for the R10 glbs. The glbs themselves are gitignored: copy /mnt/project-files/BADGER_R10/models/*.glb into assets/official/UNSC/vehicles/badger_r10_2026-12-08/ (shas in BADGER_R10/SHA256.txt). Without them the ON arm has no model: check before the cut.

## Checks (measured, cloud, xvfb opengl3)
- Gauge probe_cobra.gd --view=behind, data ON: BADGER-MODEL PASS (R10), BADGER-LOCK PASS (rail slide 1.88 m), BADGER-COLLOCK PASS (17 -> 20), BADGER-COLDRIVE PASS (17), COBRA: PASS. gauge_on.log
- RED REACH_BADGER_CONTROL=noswap: BADGER-COLLOCK FAIL (17 -> 17), COBRA: FAIL (1). red_noswap.log
- env REACH_BADGER_R9_V68=off (R5 Cobra) run timed out at 500 s in the cloud with no rows (R5 path not exercised here; cloud artifact guess, not diagnosed). envoff_timeout.log

## PLAY_SAFE
- set "REACH_BADGER_R9_V68=off" (= R5 Cobra). MISSING from R2B/PLAY_SAFE_MONDAYSTACK2_plus_36.bat: add at the next bat cut.

## PC rows owed
- probe_cobra.gd seat view (real keys) with R10 on the PC tree; one look at the lock clip in game (the 0.15 m wheel push beat, lock now 3.0 s vs R9 2.6 s).
- env-off arm on the PC (R5 Cobra) to confirm the put-back.
