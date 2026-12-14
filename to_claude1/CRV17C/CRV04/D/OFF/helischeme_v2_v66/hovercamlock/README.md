# hovercamlock_v70: hover mouse Y does nothing, camera locked (Claude1 ruling 15:24Z 14 Dec, COORD_CORRECTIONS_1524Z item 2)
Base: main fec5a422 + red-thread chain 1-9 (CHAIN_redthread_fec5a422.md), commit 9e37c776. Diff: hovercamlock_v70_on_fec5a422_chain10.diff (sha256 cda231f8).
Files: fps/v67/flightctl/flightctl.gd (mouse(): with the switch ON the hover camera pitch fc_cam stays 0 on mouse Y; camlock_on()), data/v67/flightctl.json (flag true + doc), data/v70/swreg.json (entry, default true), tests/v70hovercam/run.sh.
Default ON. PLAY_SAFE line: set REACH_HOVERCAMLOCK_V70=off  (off = V67S4b: mouse Y pitches the hover camera and the gimballed gun follows it).

## Gauge (AXES probe, seated Drawbridge in hover, real input)
ON:  mouseY camera-vs-craft pitch -0.31 deg (was -60.00), craft pitch +0.31 -> HOVERCAM: PASS (all bars: W/S pitch, A/D roll, mouse X yaw, mouse Y craft 0, mouse Y camera 0, Alt free look camera +31.9 deg with craft yaw -1.3).
RED REACH_HOVERCAMLOCK_V70=off: mouseY camera -60.00 deg -> HOVERCAM: FAIL.
Logs: logs/gauge_ON.log, logs/gauge_RED_off.log.

## Open for Claude1 (one line)
The probe's other camera bar, "camera follows craft pitch (W/S)", is still NO: W tilts the craft 10.7 deg and the chase camera stays level with the horizon (it follows heading, not tilt; flightctl camera() by design). If "locked to the craft" also means the camera tilts with W/S, that is a small follow-up (look_pitch from the hull pitch) and a feel change; not done without a word.
## Owed
PC feel row (Costa flies the Drawbridge in hover: mouse Y = nothing). Gun: with the camera level, the chin gun aims at the screen centre inside its cone as before (aim line unchanged except no mouse-Y pitch).
