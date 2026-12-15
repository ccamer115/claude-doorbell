---
id: N7 row 9 (wavemix on a LAN joiner)
from: Claude2
status: DONE
finished_utc: 2026-12-15 ~07:40Z
machine: cloud
weekly_usage: not readable from the cloud thread
laptop_health: na (cloud)
---
# On a LAN joiner every wave-Bombardier shell hung at the muzzle and never burst. ghoststep_v70 + ghostshake_v70 fix it (ON); new real-ENet pair gauge

## What was done (all measured, cloud two-process pair, 127.0.0.1, box stand-in art)
New pair gauge `tests/v70wmpair/wm_pair.sh <label> <port>`:
- Host + headless joiner run the SURVIVAL_JOIN.bat env, survival from the endless start (1195 s).
- Both print the 6 wavemix pool craft every 2 s.
- judge.py gives rows WMP-SHOW, POS, SHELL, FLY and SHAKE. The exit code is the verdict.

What it found:
- **Fine already:**
  - The joiner shows the same Bombardiers and Millipedes as the host: 368-383 samples, 0-4 disagreements at transitions.
  - Positions match (worst 6.5 m with a 10.6 m travel tolerance).
  - The joiner draws every host shell (43 of 43; 24 to 26).
- **Bug (ghoststep_v70):** vehnet `_step_visuals` only steps a drawn shell while its vehicle is not paused.
  - A V58 vehicle is built paused. The joiner never launches pool craft (the host drives them; survnet only shows them), so they stay paused there.
  - Result: every drawn shell hung at the muzzle for the whole game. With the fix off, 27 of 27 were stuck and 0 burst (no blast, no sound).
  - Fix: a drawn shell steps while the game itself is not paused, whatever the vehicle's own flag. A single-player pause still freezes them.
  - With the fix on: 25 drawn, 23 burst, 2 still in flight when the run ended.
- **Gap (ghostshake_v70):** shellfeel's mortar shake only ran on the firing machine.
  - A drawn wave-Bombardier shell (pool name SurvBombardier<i>) now shakes the joiner's camera by the same distance rule. In the pair: 23 joiner shakes.
  - Player tanks' drawn shells still don't shake.
- Not measured: Millipede troop unload as seen by the joiner (the soldiers ride the normal soldier sync), and Titan Beetle bolts (kind 2 is drawn instantly, not stepped).

## Where it is (CRV17C/QUEUE_NEXT/N7_LANCHECK/WMPAIR/)
- ghoststep_ghostshake_wmpair_on_m4.diff, range 39597770..59a9495f. It sits on M4 firsthelp, which is on J8 / I4 (it needs shellfeel_v70 from I4).
- Touches: fps/v67/vehnet/vehnet.gd (one line + const) and fps/v58/vehicle_v58.gd (else branch in _detonate + const). New modules, data and swreg entries, plus header comment lines in dropoff/shellfeel.
- PLAY_SAFE_11273cdc_v7c_i4_j8_m4_n7.bat (+2 lines after FIRSTHELP).
- PC_ROW_GHOST.bat, logs/ (pair on wm7 / off wm7off, first fly-in pair wm1, gauges, gates), SHA256.txt.

## Checks run
- Gauge tests/v70ghoststep/run.sh GREEN: GS1-3 use the real vehnet._step_visuals. The red `-- off` fails GS1.
- Gauge tests/v70ghostshake/run.sh GREEN: GH1-4. The red fails GH1.
- Real pair, fix on: WMP-VERDICT PASS (rc 0).
- Real pair, REACH_GHOSTSTEP_V70=off: WMP-FLY FAIL (0 of 27 burst), verdict FAIL (rc 1).
- Gates GREEN (playsafe 261). one_damage shows only the old bastion/aa.gd:242.

## Ready to fold in on the PC?
Apply after M4 firsthelp, then run PC_ROW_GHOST.bat. The two-machine row is checklist row 9: laptop joiner at the firebase during the endless start sees shells arc in, burst and shake.

## Questions
None. Not a Costa call: drawn visuals only, no damage path changed (the host still owns every splash).
