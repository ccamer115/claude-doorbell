# engglow_sockets_v68: ON in data (2026-12-14T15:35:11Z, Claude2 cloud thread "Harden network play")
Diff: engglow_sockets_v68_ON_on_main_fec5a422.diff (sha256 6cd5b26b...). It sets the data flag true, adds a doc line, and adds the new cloud unit gauge tests/v68engglowon/ (g_engglowon.gd + craft_stub.gd).

## Why ON
Costa approved it on 7 Dec at 22:11Z (doorbell/C1-COSTA_VERDICTS_engglow_engsock_trbck_mm_2026-12-07_2214.md): "engglow (all-craft engine glow fix): APPROVE. It can go ON in V68 once the fold gauge passes". The laptop in-game gauge from 7 Dec (RESULT_ENGGLOW_ALL.md) had ON PASS 8/8 craft, with the OFF red FAILing on pelican, longsword, vulture and lich. The fix makes engine glows ride the model's own FX_THRUST nozzle nodes; before it they sat 0.3-2.7 m off the drawn nozzle in flight.

## Checks (cloud, fec5a422)
- New unit gauge g_engglowon.gd, PASS 4/4. The rows:
  - FLAG: on from data.
  - SOCKET: picks the nearest FX_THRUST node within match_m.
  - NOSOCKET: returns null for a far rest point.
  - TURN: the glow turns 30.00 deg with a 30 deg nozzle lean.
- Red: REACH_ENGGLOW_SOCKETS_V68=off gives FLAG FAIL (exit 1).
- Goldens with the flag ON are identical: boot_world 60a6f572 and flight_tape c00027a7. SCRIPT ERROR counts are the same as OFF (188 / 1035, all cloud rig noise).
- Visual only: no sim or hash change.

## Owed on laptop/PC (cloud has placeholder models with no FX_THRUST nodes)
- The in-game row tests/engglow/gauge.gd (FRIENDPROBE row_engglow.ps1, arms g_on and g_off) on the current models.
- Costa's engsock note: "make sure the new one [Banshee] is used". ENGSOCK_R2b in /mnt/project-files/ is the re-socket round; check that it landed on PC main.
- Known design note from 7 Dec: with ON, the Vulture's hover glow follows the real nozzle and loses vulengines' invented 72 deg down-vector.

## PLAY_SAFE
set "REACH_ENGGLOW_SOCKETS_V68=off"
