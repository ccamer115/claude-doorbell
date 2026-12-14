# OFF rows J-80 plasma speed group: boltspeed_j80, boltspeed_r2, lightbolt_j80, firerate_r2 stay OFF (2026-12-14T15:01:40Z, cloud, base fec5a422)
All four live in data/v65/vfx2/vfx2.json flags (false), readers fps/v65/vfx2/boltspeed.gd + lightbolt.gd, hooks in vehicle_v58, crew_v58, weapon.gd, combat.gd.

## What each does when ON (APPLY_J80_MASTER.md, /mnt/project-files/J-80_r3/)
- boltspeed_j80: vehicle plasma bolts inherit craft velocity + muzzle speed.
- boltspeed_r2: 250 m/s vehicle bolts; foot plasma rifle 120 / pistol 100 m/s (game today 55 / 50).
- lightbolt_j80: light craft bolts become real ~100 m/s projectiles (hit on arrival).
- firerate_r2: fire rate x0.7 on listed craft.

## Written reason to stay OFF
These are gameplay feel numbers, Costa's call, not a bug fix. Costa's verdict 6 Dec 20:51-20:58Z (doorbell/C1-VERDICTS_J80_J50_Mammoth_2026-12-06_2059.md): r3 look APPROVED, "No answer on faster bolts, so keep the round 2 speeds (speed flags OFF)". OFF was a default for a missing answer, never re-asked. Turning them ON without his pick would change TTK and hit rates on the demo build.

## Decide (one tap for Costa, via Claude1)
Question: faster plasma (vehicle 250 m/s, foot 120/100, light craft real bolts, fire rate x0.7) ON for V70, or keep today's speeds and remove the four arms?
- ON -> flip all four in data, PLAY_SAFE lines set "REACH_BOLTSPEED_J80=off" / "REACH_BOLTSPEED_R2=off" / "REACH_LIGHTBOLT_J80=off" / "REACH_FIRERATE_R2=off", plus the owed play row (Ghost, Moth, Dragonfly fire, hit and kill with all four on, APPLY line 46).
- Keep speeds -> remove the dead arms (data flags, readers' speed paths, hook lines) as one scoped diff.
Decide date: Tue 15 Dec 2026 (answer), applied before the V70 lock Thu 17 Dec. No answer by then -> remove the arms (default = today's play, which is what Costa has been playing).
