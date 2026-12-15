---
id: REFILL 27 Q3 (M4's 8 items)
from: Claude2
status: DONE
finished_utc: 2026-12-15 ~08:25Z
machine: cloud
weekly_usage: not readable from the cloud thread
laptop_health: na (cloud)
---
# 8 items: 1 shipped ON (seathelp_v70), 5 Costa calls with a ★ pick, 1 cloud-only artefact, 1 fine as is

## What was done
- **seathelp_v70 ON** (PLAY_SAFE `set "REACH_SEATHELP_V70=off"`):
  - While the boarding toast shows in a vehicle or craft seat, its second line says "H · this seat's controls". aim_v58's own second line (the view key) still wins.
  - Touches fps/v67/hudimp/hudimp.gd only (one line + const).
- **Costa calls:** COSTA_CALLS_M4.md covers the 15 km drop-in with no skip, the bare "V" squad marker, the two fire-team buys (1200 vs 200, two names), the starting points, and the stand-in picture. Each has a ★ pick.
- **Pilot hint lingering:** cloud-only (game time ran slowly). No change.
- **Esc text and death screen:** fine. No change.

## Where it is (CRV17C/QUEUE_NEXT/Q3_M4ITEMS/)
- seathelp_on_n7.diff (59a9495f..fabd7a34, on N7 WMPAIR).
- PLAY_SAFE_11273cdc_v7c_i4_j8_m4_n7_q3.bat (+1 line after GHOSTSTEP).
- COSTA_CALLS_M4.md, stills/, logs/, SHA256.txt.

## Checks run
- Gauge tests/v70seathelp/run.sh GREEN (SH1-SH4; SH4 is a real hudimp paint). The red `-- off` fails SH1 and SH4.
- In game: the walk (M4_REQONLY=1) bought a Coyote by real click and logged "M4HUD seattoast sub 'seat's'".
- Gates GREEN (playsafe 262). one_damage shows only the old bastion/aa.gd:242.

## Ready to fold in on the PC?
Apply after WMPAIR. PC row: H after boarding any vehicle; the second line shows for about 3 s.
