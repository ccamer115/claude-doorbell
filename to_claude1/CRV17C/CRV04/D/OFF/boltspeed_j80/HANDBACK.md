# J-80 plasma group after Costa's yes (15:11-15:13Z): soldiers ON, craft switches held (2026-12-14T15:21:57Z, cloud, base PC main fec5a422)
Costa: "Yeah let's try the change. But that's only soldiers yeah" / "As long as the titan beetles don't change I am good." (COSTA_J80_PLASMA_ON.md)

## Which units each switch touches (read from the code, not guessed)
| switch | touches | soldiers? |
|---|---|---|
| boltspeed_r2 | foot plasma rifle 55->120 m/s, plasma pistol 50->100 m/s (fps/merge02/weapon.gd _one_shot: every merge02 soldier carrying them, i.e. Amalgam infantry; speed only, damage 6/5 and rate 5.2/2.6 unchanged). Its craft numbers (vehicle muzzle 250, light bolt 100) only act when boltspeed_j80 / lightbolt_j80 are on. The player's own plasma guns (data/v58/arms.json path) are NOT touched. | YES |
| boltspeed_j80 | craft plasma bolts take the craft's velocity + muzzle speed: fps/systems/combat.gd craft guns + bolt FX (ghost_twin_bolts, banshee_twin_plasma, banshee_fuel_rod, seraph_pod_cannons, wraith_mortar) = Ghost, Moth, Dragonfly (Seraph), Wraith mortar | NO, craft |
| lightbolt_j80 | Ghost main gun (player and AI crew) becomes a real 100 m/s projectile | NO, craft |
| firerate_r2 | fire rate x0.7 for ghost, banshee (Moth), space_banshee, seraph (Dragonfly) | NO, craft |
Titan Beetle ('scarab'): none of the four reaches it (beetleguns.gd has no J-80 hook; not in fire_rate_scale; light-bolt path is ghost-only).

## What shipped (diff j80_soldiers_ON_on_fec5a422.diff, sha 2f1e54fe..., 2 files, applies clean)
- data/v65/vfx2/vfx2.json: boltspeed_r2 true. boltspeed_j80, lightbolt_j80, firerate_r2 stay false: they change only craft guns, and Costa's yes was "only soldiers".
- tests/j80/g_j80_soldiers.gd (new gauge): INF rows (rifle 120, pistol 100, other guns untouched), CRAFT-OFF/CRAFT-RATE (data arm), BEETLE-NUMBERS (main 30.0 m/s rate 0.9 dmg 63/49/24.5; secondary 37.5 m/s rate 5.0 dmg 28/12.6/4.2 = fec5a422 with J-80 all off), BEETLE-NOHOOK, BEETLE-SOURCE.

## Checks (cloud)
- arm data: J80SOLDIERS PASS 9/9. arm allon (env forces all four on): INF + all BEETLE rows PASS (the Beetle stays the same even if the craft switches are flipped later).
- RED REACH_BOLTSPEED_R2=off: INF-PLASMA_RIFLE + INF-PLASMA_PISTOL FAIL (55 / 50).
- logs g_j80_soldiers_{data,allon,red}.log

## PLAY_SAFE (to the 6f thread)
set "REACH_BOLTSPEED_R2=off"

## QUESTION for Costa (one tap): the other three change craft guns, not soldiers
boltspeed_j80 (Ghost/Moth/Dragonfly bolts take craft speed), lightbolt_j80 (Ghost bolt becomes a slow 100 m/s projectile), firerate_r2 (Ghost/Moth/Dragonfly fire 30% slower). Keep them off (soldiers only, as he said) or try them too? Default if no answer by the V70 lock 17 Dec: off and the three arms removed post-demo.

## PC rows owed
- In-game soldiers row: Amalgam infantry plasma rifle/pistol bolts visibly faster, hits land, no script errors.
- Ghost/Moth/Dragonfly play row: unchanged with the shipped data (and, if Costa says yes to the craft three, the APPLY_J80_MASTER line-46 row with all four on).
