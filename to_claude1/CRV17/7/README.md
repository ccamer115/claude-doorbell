# CRV17 item 7: vehicle_v58.gd:1086 "overwrites the solved sol.speed with 100" — NO PATCH (diagnosed as Costa's rule, not a bug). Fiction: a video game.
Base main 8d973774, read in code (cloud). Nothing changed.

## What the line is
`fps/v58/vehicle_v58.gd` `_launch_shell()` (8d973774 lines 1078-1087):
```
var speed := float(sol.speed)
...
speed = float(rounds_cfg.get("speed", 100.0))
dir = _vd_dir(xf.origin, bore)
```
`100.0` is only the fallback; every tank gun has its own `speed` in data/v58/veh2.json (Scorpion 110, raised by shellspeed_v61; Wraith 60).
The laptop's older copies show where it came from (`fps/v58/vehicle_v58.gd.orig:892-894`, `.geardmg_v67.bak:967-969`):
```
if V58.flag("veh_aim_v58"):   # V58 VEHDRIVE (play note 10): no arc assist; the shell leaves at the gun's own speed toward the point under the cross ...
    speed = float(rounds_cfg.get("speed", 100.0))
    dir = _vd_dir(xf.origin, bore)
```
So it is the veh_aim_v58 rule from Costa's play note 10 (data/v58/vehdrive.json: "the tank guns fire toward the point under the cross (no arc assist; the player judges the drop)"), folded ON when the switches were flattened. The `if` was dropped and the solver's speed became dead code. It is not an accidental overwrite.

## Why no patch
"Fixing" it (using `sol.speed`) would bring back the arc assist Costa turned off. Flat guns (lob_min 0: Scorpion, Cobra, Rhino, Elephant, Wolverine, rocket Warthog) never had a lower solved speed anyway (`_solve` keeps vmax when lob_min is 0), so for them nothing would change. Only the Wraith mortar (lob_min 0.62) would change: its shells would drop short to land on the cross.

## If Claude1 / Costa want it
A one-line switched patch (keep `sol.speed` for lob_min > 0 guns only, i.e. the Wraith mortar lands on the cross) is easy, but it is a gameplay call. Proposed question for Costa: "Wraith mortar: A ★ keep as is (full speed, you judge the drop, play note 10) / B lob lands on the cross".
Code-craft cleanup (remove the dead `sol`/`elev` lines, keep behaviour) is possible but not worth a pre-freeze change.
