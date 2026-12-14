# helischeme_v2_v66 after Claude1's ruling (14:59Z): RETIRE diff ready (5a2050a3). The live hover path already flies the ruled scheme on every craft axis. One camera point needs a look. 2026-12-14T15:06Z (date -u)
## Probe: tests/v70offrows/ri_hoveraxes.gd, seated Drawbridge (pelican), main fec5a422, real input only
- Boot as the flight_tape golden: plain desert, possession.enter = the E call. Then 3 s Space climb and a 2 s settle.
- Each input alone for 60 ticks, minus the drift of the 60 hands-off ticks before it. Log: logs/hoveraxes_live_drawbridge_fec5a422.txt.

| input | craft pitch | craft yaw | craft roll | camera vs craft |
|---|---|---|---|---|
| W | -10.7 deg | 0 | 0 | camera pitch +10.7 (stays level) |
| S | +10.7 deg | 0 | 0 | camera pitch -10.7 (stays level) |
| A | 0 | 0.1 | +22.3 deg | |
| D | -0.4 | 3.2 | -22.7 deg | |
| mouse X | -0.8 | -18.3 deg | 1.8 | camera yaw follows (-0.03) |
| mouse Y | 0.3 | 2.0 (drift) | -0.4 | camera pitch -60 deg (the mouse swings the chase camera up/down) |
| Alt + mouse X | 0 | -1.3 | 0.1 | camera yaw +31.9 deg (free look; craft holds heading) |

## Against the ruled scheme
- YES: W/S pitch, A/D roll, mouse X yaw, mouse Y moves the craft not at all, Alt free look, camera follows craft yaw.
- NOT quite: mouse Y swings the chase camera up/down (60 deg here), and the chase camera stays horizon-level when the craft pitches. If "mouse up/down nothing / camera locked" means the camera too, that is a small camera change in the hover chase cam. It is NOT what heli2 does.
## Why restoring heli2 is the wrong fix either way
heli2.gd (#87 v2, 1 Dec) is a different scheme:
- W/S thrust forward/back with the hull kept level (no pitch).
- A/D strafe (no roll).
- Mouse Y aims the gimballed gun, and the camera follows the gun.
Restoring it ON would take away the W/S pitch and A/D roll the ruling asks for.
## Shipped as ready (apply if the ruling stands)
- helischeme_v2_RETIRE_on_fec5a422+chain.diff (sha256 5a2050a3...):
  - The never-read data flag is replaced by a "_retired" note, with the probe as the reason.
  - The swreg entry is removed.
  - The probe is added.
  - heli2.gd code is untouched: on() stays false, the module stays for its tests, and nothing is deleted without OK.
- Gauge: deadflag.py helischeme_v2_v66 PASS; red (flag back) FAIL.
- PLAY_SAFE: none (nothing to switch).
- Open question for Claude1/Costa: should mouse Y in hover also leave the camera alone (camera pitch locked)? If yes, that is a new small item (hover chase cam), with this probe's "mouse Y moves the camera not at all" bar as its gauge (it reads NO today = the red).
