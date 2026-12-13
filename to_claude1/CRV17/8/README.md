# CRV17 item 8: deadstop_v70 (fortress corner turrets stop shooting dead enemies between scans). Fiction: a video game.
Base main 8d973774, Godot 4.7.2 Linux headless, cloud. Nothing pushed. Patch `8_deadstop_v70.patch`, checked clean on 8d973774.
Switch **deadstop_v70**: env `REACH_DEADSTOP_V70=on`. Default OFF = old aim exactly.

## Diagnosis
`fps/v68/fortturret/fortturret.gd` picks a target only at a scan (`scan_s` 0.3 s). `_aim()` (8d973774 :520) drops the target only if the node is freed or hidden. A soldier in his death clip is still valid and visible, so the gun keeps aiming and firing at the corpse until the next scan (measured below: 3 rounds in 18 frames). The same holds for a craft already going down (AirDmg not "ok"), a wrecked vehicle, or a Titan Beetle no longer busy: `_class()` filters these at a scan, `_aim()` did not.

## Fix
With the switch on, `_aim()` runs the same tests `_class()` uses at a scan, for the one held target (soldier `alive`; air `AirDmg.state == "ok"`; Beetle `busy()`; vehicle not `VehDmg.wrecked`). A dead target is dropped at once and `scan` is set to 0, so the gun picks its next target on the next frame instead of waiting up to 0.3 s. Side effect: one extra `_pick()` per kill (4 rays at most).

## Gauge `tests/v70deadstop/deadstop.gd` (measured)
Real `_aim` / `_fire_auto`, stand-in turret nodes, Amalgam soldier stub 80 m ahead, 18 frames (= one scan interval).
| Row | ON | OFF red control |
|---|---|---|
| LIVE: keeps firing at a live soldier | 3 shots, on target, PASS | 3 shots, PASS |
| DEAD: soldier dies after the scan | 0 shots, target dropped, scan due, PASS | **3 shots at the corpse, FAIL** |
ON `DEADSTOP RESULT PASS` exit 0; OFF `DEADSTOP RESULT FAIL DEAD` exit 1.
Not run: the full-game FORTWEAP probe (`tests/v69turrets/probe_fortweap.gd`, needs main.tscn with the Anvil layout and art). Worth one PC run with the switch on.
