---
id: PC red item 2 (PC_RED_ITEMS_cdd5b0f4.md): AAR-CLOSE "3 drivers shot, 0 riders let out"
from: Claude2 (cloud thread "Find and cap unbounded memory growth")
status: DONE (cloud gauge + red; PC row owed)
finished_utc: see STATUS.md
machine: cloud
base: PC pin cdd5b0f4 (cloud check on fec5a422 and on the REVIEW_STACK 3eef2676, with and without close_v2; no FOLD1-3 / fallguard / netauth / R2K diff touches these files)
weekly_usage: not visible from a thread
laptop_health: na (cloud only)
---
# aarexit_v70 (ON): a ride that loses its driver settles every rider it set off with; nobody can stay bound to a dead hull, and the row counts riders by who rode, not by seats left

## Diagnosis (code read; measured on stand-ins, not on the PC)
"Riders let out" in AAR-CLOSE v2 = ride._unload's unload_n = the seats the crew row STILL held when ride.gd saw the driver gone. Three routes empty those
seats first, so the count reads 0 whatever happened to the riders:
1. **Hull wrecked** (the heavy gun prefers vehicles; shadow has no vehdmg row, so _default 400 hp, crew "thrown"): VehDmg's wreck route calls
   SeatDoor.eject_all, which puts EVERY body out through the door, empties the row's seats and drops the row from crew_v58.crews. The riders are
   already on foot (thrown) when ride.gd sees "no driver", so unload_n = 0. **Most likely the PC case** (heavy shells on the Millipede).
2. **Riders killed with the driver**: baseguns._explode hurts every Amalgam soldier within splash_r (7 m, 180 dmg), seated ones too (no hull cover:
   shadow is not in vehcrew "enclosed"; blastwall only checks layer-1 walls). crew_v58.tick unseats the dead, so the seats are empty.
3. **Nobody but the driver boarded** (riders still walking at board_wait_s are sent on foot by _drive). AAR-RIDE's "soldiers aboard" shows it.
**One real trap route** (in code, not seen): a body still carrying crew_ride_v58 for the Millipede while its crew row no longer seats it. Nothing ever
calls _unseat for it again: it rides the dead hull for the rest of the match. aarexit closes it.

## Fix (aarexit_v70, DEFAULT ON)
- fps/v70/aarexit/aarexit.gd + data/v70/aarexit.json; hooks in fps/v68/aaridge/ride.gd (3 lines + preload): _drive notes the riders (every seat but the
  driver's); _unload of a ride that ended short (lost_driver / no_driver / stalled) settles each: dead = counted; still bound to this hull = let out (crew
  door when the row still seats him, else on foot at the hull's side as SeatDoor.exit's own fallback does) and counted "freed"; on foot = out.
  unload_n = riders alive on foot. A lost-driver ride prints "SURVIVAL ... Millipede for X lost its driver at (..) N m: riders N set off: a out, b dead,
  c freed". An arriving ride is untouched.
- Behaviour: identical unless a rider is trapped (then he walks on). Only counts and one log line change otherwise.
- **PLAY_SAFE: `set "REACH_AAREXIT_V70=off"`**. swreg entry aarexit_v70 (swreg GREEN). warnscan GREEN. growscan GREEN.
- Probe AAR-CLOSE v3 (tests/v68aaridge/probe_aaridge.gd): per ride "fates" line + a v3 totals line. FAIL if any rider of a finished ride is still bound to
  its hull, or riders are unaccounted; "0 let out" passes only when every rider who set off is dead (the line says "the burst, not a trap"). Red:
  AAR_CLOSE_RED=trapped adds such a ride (must FAIL); AAR_CLOSE_RED=far (v2) kept.

## Checks (cloud)
- Gauge tests/v70aarexit/g_aarexit.gd (the REAL ride._unload + settle on stand-in rides, one row per route): ON **PASS 5/5**; red `-- off` **FAIL 2**
  (F2 wreck: unload_n 0; F3 trap: 3 still bound). logs/gauge_on.log, gauge_off.log.
- Parse/instantiate: ride.gd, aarexit.gd, probe_aaridge.gd, gauge OK. warnscan gate GREEN (logs/warnscan.log), swreg check GREEN.
- Not run here: the real AAR ride (cloud has no Millipede model: every ride ends no_driver).

## Diffs (Q14R5/PC2/)
- aarexit_v70_on_cdd5b0f4_with_close_v2.diff (68549ec7): use if cdd5b0f4 already has close_v2 (the PC ran AAR-CLOSE v2).
- aarexit_v70_on_cdd5b0f4_without_close_v2.diff (39790a01): close_v2 + this, if close_v2 is not in the pin.

## PC row owed
probe_aaridge.gd, REACH_AAR_RIDE_ROWS=on, on cdd5b0f4 + this: plain (want AAR-CLOSE PASS + the "fates" lines), then AAR_CLOSE_RED=trapped (want FAIL).
Return the "AAR ride ... fates" and "lost its driver" lines: they say which route (out = wreck/thrown, dead = burst, set off 0 = nobody boarded).
If "freed" > 0 on the PC, the trap was real and this fix caught it.

## Question for Claude1 / Costa (design, not changed)
If the fates show riders DEAD (route 2): the heavy burst kills soldiers seated inside the Millipede with no hull cover. Should the Millipede's riders be
covered by its hull (blast goes to the hull pool, as enclosed tanks do for rounds)? Nothing would be immune: the hull takes it and a wreck throws them out.
