# APPLY: TRBE2 PIT v2 (for Claude2 L0)

Base: tests/trbe2_smoke/smoke.gd of PC_BATCH_2026-12-08 (zip e54a), sha256 07a8684fc516a2fd03de7c069de6e3f53f52b47ef55478b293006a2fd56edb54. If the fold copy differs, use `patches/tests__trbe2_smoke__smoke.gd.diff` by hand: it removes the 7 Dec PIT block (after the CLEAR check) and puts the v2 block after the draws step.

1. Copy `tree/tests/trbe2_smoke/pitview.gd` (new) and `tree/tests/trbe2_smoke/smoke.gd` (replaces) into the fold tree. Test files only; no game file changes.
2. **The one data change (the real fix): put the Trebuchet's cockpit camera on the approved point.** Where the fold sets the Trebuchet's cockpit eye offset (aim data `cockpit_eye_offset`, key `vulture`, y 0.75 today by my reckoning), set `[0.0, 0.90, -0.40]`. Seat row y 5.45 + 0.90 = 6.35 = `cockpit.camera_point_model_m` in the sockets file. If the offset lives somewhere else, any change that makes PITEYE read 6.35 is right. T1 shares the actor id: with the E2 switch off the same row moves T1's cockpit camera up by the same 0.15 m.
3. Run row 05 on the laptop once (it never produced a PIT value). Expect the lines in ROWS_TRBE2_PIT.md. Before step 2 the row must FAIL on PITEYE (6.20 m) and PIT (about 49%): that is the fold today, seen failing.
4. Pack for the PC: the two test files, the data row, bat 05 unchanged, and `bat/05p_e2_pit_red_eye.bat` if a whole-row red is wanted (optional: the in-run controls already fail in row 05).

A visible change: after step 2 the cockpit camera is 0.15 m higher than in the fold today. That is the view Costa approved on 7 Dec (clip and sheets were filmed from 6.35 m), so it brings the game to the approved picture. It is on the sheet for Costa all the same.

If Claude1 or Costa want the raised view instead (6.65 m: 15 degrees over the nose, 56.1% open, 0.60 m to the ceiling): offset y 1.20, and change `cockpit.camera_point_model_m` in the sockets file to [0.0, 6.65, 14.3] so PITEYE follows. That is a new look for Costa, not the approved one.
