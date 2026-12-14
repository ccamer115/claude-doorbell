# J-80 plasma group: all four ON, Titan Beetle excluded (2026-12-14T15:34:49Z, cloud, base PC main fec5a422)
Costa 15:11-15:13Z: "Yeah let's try the change" / "As long as the titan beetles don't change I am good." Claude1 15:24Z (COORD_CORRECTIONS_1524Z.md): all four ON, only the Beetle excluded. Supersedes the 15:21Z soldiers-only diff (superseded_soldiers_only/).

## Which units each switch touches (read from the code)
| switch | touches |
|---|---|
| boltspeed_r2 | foot plasma rifle 55->120 m/s, plasma pistol 50->100 m/s (fps/merge02/weapon.gd: every merge02 soldier carrying them = Amalgam infantry; speed only, damage 6/5 and rate 5.2/2.6 unchanged; the player's own plasma guns, data/v58/arms.json path, NOT touched). Also sets the craft numbers below (250 / 100). |
| boltspeed_j80 | craft plasma bolts leave at craft velocity + 250 m/s (fps/systems/combat.gd craft guns) and the packages draw them where they really are (no 38 % lead): Ghost, Moth (banshee), space Banshee, Dragonfly (seraph), Moth fuel rod, Wraith mortar |
| lightbolt_j80 | Ghost main gun, player and AI crew: a real 100 m/s projectile (+ craft speed) that hits on arrival; AI crews lead it |
| firerate_r2 | fire rate x0.7: ghost, banshee (Moth), space_banshee, seraph (Dragonfly) |
| NOT touched | Titan Beetle ('scarab'), UNSC vehicles and craft (Hawk, Drawbridge, Trebuchet, Lance...), tanks, all non-plasma guns |

## Titan Beetle exclusion
Numbers were never reached (beetleguns has its own speed/rate/damage; not in fire_rate_scale; light bolt is ghost-only). One real leak found and closed: the Beetle fires THROUGH the banshee_twin_plasma (main) and ghost_twin_bolts (secondary) packages, whose bolt drawing changes with boltspeed_j80 (drops the 38 % lead). Fix: beetleguns marks its shots keep_lead; host.gd hands it to the package per shot; both packages keep the old drawing for those shots.

## Diff j80_all4_ON_on_fec5a422.diff (sha b26551e5..., 6 files, git apply --check clean on fec5a422)
- data/v65/vfx2/vfx2.json: boltspeed_j80, boltspeed_r2, lightbolt_j80, firerate_r2 true.
- fps/v67/beetleguns/beetleguns.gd (+2), fps/v65/vfx2/host.gd (+1), wfx01/banshee_twin_plasma/effect.gd and wfx01/ghost_twin_bolts/effect.gd (+1 var, 1 line): keep_lead.
- tests/j80/g_j80_soldiers.gd: INF x3, CRAFT-ON, CRAFT-RATE (0.7 x4), CRAFT-SPEED (250 / 100), BEETLE-NUMBERS (main 30.0 m/s rate 0.9 dmg 63/49/24.5; secondary 37.5 m/s rate 5.0 dmg 28/12.6/4.2 = fec5a422 with J-80 all off), BEETLE-NOHOOK, BEETLE-SOURCE, BEETLE-DRAW.

## Checks (cloud)
- Data: J80SOLDIERS PASS 11/11 (g_j80_data.log).
- REDs: BOLTSPEED_R2=off -> INF rifle/pistol + CRAFT-SPEED FAIL; FIRERATE_R2=off -> CRAFT-ON + CRAFT-RATE FAIL; BOLTSPEED_J80=off -> CRAFT-ON FAIL; LIGHTBOLT_J80=off -> CRAFT-ON FAIL; keep_lead line removed from beetleguns -> BEETLE-DRAW FAIL. (red_*.log)
- Not checked in the cloud: real firing (the cloud Beetle and craft do not fire: art missing).

## PLAY_SAFE (sent to the 6f thread)
set "REACH_BOLTSPEED_J80=off"
set "REACH_BOLTSPEED_R2=off"
set "REACH_LIGHTBOLT_J80=off"
set "REACH_FIRERATE_R2=off"

## PC rows owed
- Ghost / Moth / Dragonfly play row (APPLY_J80_MASTER line 46): fire, hit, kill; Ghost bolt visibly travels; 30 % slower fire.
- Soldiers row: Amalgam rifle/pistol bolts faster, hits land.
- Titan Beetle row: probe_beetlegun --gate=guns same BG- numbers as before; bolts look the same.
