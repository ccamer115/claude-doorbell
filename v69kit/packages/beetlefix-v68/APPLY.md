# beetlefix_v68 v1: Titan Beetle through walls, shields, slower top gun, slow laser (Costa, playing V68, 10 Dec 2026 12:09Z + 12:12Z)

Costa: "The Titan Beetle is shooting me through the walls of the firebase." + "its guns are bypassing my shields", "the top gun ... slow down its shots by another 50%", "probably does a little too less damage now", "the front laser is still instant ... like a hit tracker. It needs to be really slow laser."

## Cause (measured, cloud runner, V68 fold2 + beetleslow v1)
- **Walls:** the bolts and the beam did stop on the wall, but their splash (main 3.5 m, beam 3 m) had no wall check, so a player standing behind a wall still got hurt: 144.8 damage in 20 s behind a 0.6 m wall (row BF_red_off). And the survival Beetle (beetle_drive.gd) gives the fire order on distance alone, aiming at the player's exact spot through the wall.
- **Shields:** beetleguns.gd called `vitals.damage` directly. Every soldier round goes through `FeelBus.player_hit` (the shield) first; the Beetle skipped it.
- **Laser:** the beam bent straight onto the aim point inside 0.2 rad (about 11 degrees) every tick, and its front stays at the contact length, so a dodge got re-hit at once. That is the "hit tracker".

## What changes (switch `beetlefix_v68`, env `REACH_BEETLEFIX_V68=on|off` wins; OFF = V68 + beetleslow exactly). Needs beetleslow_v68 v1 applied first.
1. Splash only reaches a player or soldier with nothing solid (layer 1: walls, buildings, rock, ground) between the impact point and their chest.
2. The survival Beetle holds fire at the player while a wall stands between its gun and him (it keeps walking toward him).
3. Every Beetle hit on the player goes through the shield first.
4. Top gun bolts x0.5 again: main 60 -> 30 m/s, repeater 75 -> 37.5 m/s. Damage x1.4 on top of beetleslow's x0.5 (so 0.7 of V68): main 24.5 per hit on the player.
5. Focus beam: its line sweeps toward the target at 0.05 rad/s (about 3 degrees per second, about 5 m/s sideways at 100 m: a running player gets out of it), its front runs out x0.25 slower (240 -> 60 m/s), and it lasts 6 s instead of 3.5 s so the slow front still reaches ~360 m.
- Every number is in `data/v68/beetlefix.json` for Costa to tune.

## Files
- `files/data/v68/beetlefix.json` sha256 ba8c3f36089e5f8f
- `files/fps/v68/beetlefix/beetlefix.gd` sha256 159071b9c743c1d5
- `files/tests/v68beetlefix/probe_beetlefix.gd` sha256 72748c2358af2e2d
- `tools/patch_beetlefix_v68.py` sha256 1d4bacf1bfac01bc

## Apply (PC, source tree that already has beetleslow_v68 v1)
1. Copy `files/*` over the source root (3 new files).
2. `python tools/patch_beetlefix_v68.py <source root>` (`--check` dry-runs; idempotent; refuses on a missing anchor):
   - `fps/v67/beetleguns/beetleguns.gd` aba9eaf9930151ad (beetleslow v1) -> 570f61ed4dac5f87
   - `fps/v67/survival/beetle_drive.gd` 93b85f7299f59702 (V68 fold2) -> bbe6c32069809f8e
3. Bats: add `set "REACH_BEETLEFIX_V68=on"` next to `REACH_BEETLESLOW_V68=on` in every bat that has it.
4. No GDExtension, no import pass (GDScript + JSON).

## Gauge (cloud runner, V68 fold2 + beetleslow v1, V68_PLAY.bat env, headless 60 fps; `--script res://tests/v68beetlefix/probe_beetlefix.gd -- --gate=player`, line `BF-GAUGE`)
| row | env | want | got |
|---|---|---|---|
| arm | REACH_BEETLEFIX_V68=on | PASS | PASS (5/5) |
| red | =off | FAIL | FAIL: 144.8 damage behind the wall, no shield, beam turns 0.119 rad/s, strafe damage 186, bolt 2.15 s |
| red | CONTROL=nosplashlos | FAIL | FAIL: 199.6 damage behind the wall |
| red | CONTROL=noshield | FAIL | FAIL: 0 shield calls |
| red | CONTROL=nosweep | FAIL | FAIL: strafe damage 103 (arm 24.5) |
| red | CONTROL=nosight | FAIL | FAIL: sight says clear behind the wall |
Arm: 0 damage behind the wall, sight held 37/37 behind it and clear 40/40 in the open; open damage still lands; shield door 145 calls (shield took the first ~70); beam line max 0.050 rad/s; main bolt 4.3 s to 120 m. Logs in `gauge_results/` (round 1 arm failed only on the sight check, whose slack was too loose; fixed to 0.75 m and re-run as round 2).

## Not covered (same direct-to-health path, not the Beetle): Dragonfly bombs (surv.gd, survnet.gd), crew plasma mortar (crew_v58), plasma grenades (foefire_v58), vehicle explosions (vehdmg_v58) also skip the shield and have no wall check on their splash.
