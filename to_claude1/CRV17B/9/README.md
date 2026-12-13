# CRV17B item 9: drivetop_v70 (_host_drive speed cap uses the craft's real top in any mode, every craft)

Base: 8d973774 + CRV17 items 1+2+12 (CRV17/12 combined diff). Patch: drivetop_v70_on_8d973774_plus_CRV17.diff (needs the CRV17 survremote.gd/json).
Switch: data/v70/survremote.json flags.drivetop_v70 = true; env REACH_DRIVETOP_V70=on|off wins. Off = the old cap exactly.

## Diagnosis (vehnet._host_drive, 8d973774)
The drive packet carries no flight mode. The host caps a joiner's drive state at tuning.maximum x 1.5 + 5 m/s, where tuning = the host copy's
CURRENT mode table. Only Falcon/Hawk had a FLIGHT-table branch. A host copy in HOVER (60 m/s) while the joiner flies FLIGHT gets every state refused
(rubber-banding, corrections every RTT) for the Drawbridge (pelican, flight 225), Trebuchet (vulture, 243) and Lich (122). Measured in the real game (gauge red).

## Fix (fps/v67/vehnet/vehnet.gd)
With the switch on, top = max(old top, _drive_top(v)) = the fastest of maximum / boostMaximum / hoverMaximum / hoverBoostMaximum over the live
tuning and dropmode_v65.hover_t / flight_t, for every craft. Still a cap: the same x1.5 + 5 margin and the same jump check, so a position skip past
what the craft can fly is refused (no wall noclip).

## Gauge: tests/v70drivetop/ri_drivetop.gd (gauge.txt; PLAY env)
Boots the real game, every craft with a dropmode, copy put in HOVER, the REAL _host_drive fed (a) a state at 0.9 x FLIGHT top: must pass,
(b) a position skip 200 m beyond the cap: must be refused.
- ON: PASS, all 7 craft (pelican, banshee, space_banshee, falcon, hawk, vulture, lich): legal ok, skip refused.
- RED REACH_DRIVETOP_V70=off: FAIL: pelican, vulture, lich legal flight speed REFUSED (skips still refused).
- Cloud: no art (missing glb/png errors in the log are the cloud tree), headless.
