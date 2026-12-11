# strike_v69 v1 (10 Dec 2026): player-called missile + orbital strikes with a designator on key 3

Fiction: a video game. Costa 10 Dec 11:44Z / 11:47Z (strikes, designator, hold ~3 s); card 11:50Z "Designator gun on key 3". Design + plan:
/mnt/project-files/strike-v69/STRIKE_V69_DESIGN_AND_BUILD_PLAN_2026-12-10.md. Thread "Build the strike designator".
Switch `strike_v69` (OFF in data/v69/strike.json; env REACH_STRIKE_V69=on|off wins). Target: built OFF for V69, ON for V70 once the PC rows pass.
Every number is a first guess for Costa's tuning pass (all in data/v69/strike.json).

## What it does (ON)
- **Key 3** raises the designator; the gun is put away and fires nothing. Keys 1 / 2 / X go back to the guns. **Right mouse** = 6x scope (mask + crosshair).
  **Mouse wheel or T** cycles MISSILE SALVO / ORBITAL LANCE; the line under the reticle shows the type, cost and READY / COOLING / OFFLINE.
- **Hold left mouse 3 s** on the target: amber laser from the hand and a filling ring. Moving the aim point more than 4 m, losing the aim point or letting
  go starts it over. Range 1,500 m (real camera ray; far sand is found by marching the desert height field).
- On lock the host checks credits (from the caller), the team-shared cooldown and, for the lance, the Orbital Uplink. Refusals say why on the HUD.
- Everyone sees a dashed amber ground ring (it follows the sand) and a countdown; anyone inside the damage radius gets **DANGER CLOSE**; UNSC soldiers
  inside the ring get a real sprint order out of it (brain.order_regroup).
- **Missile salvo** (500 cr, 60 s shared, 5 s to first impact): 6 real moving missiles (nose forward, smoke trail, shallow dive with a little weave)
  from 700 m out over the firebase side, 0.35 s apart over a 30 m spread (golden-angle, no ring/grid). Each: CFX-01 "vehicle" gasoline blast, 12 m
  radius, 260 falling to 0.
- **Orbital lance** (2,000 cr, 240 s shared, 12 s, needs the Uplink): a bright streak drops from 1,600 m in the last 0.9 s; CFX-01 "tanker" blast
  (110 m fireball) + dust column + flash. 5,000 inside 40 m, 400 falling to 0 at 90 m. A Titan Beetle takes at most 45 % of its health per lance
  (never immune, never one shot; cloud: 1000 -> 550). Cancel: hold the designator on the lance's ring again, starting inside its first 3 s: half back.
- **Friendly fire ON** (rule 21): UNSC soldiers, the caller on foot, vehicles, craft and the Uplink all take it; bodies are thrown (the vehicle
  explosion's throw). **Noise**: each impact adds shot events the soldiers hear (centre + rings at 30 m, lance also 60 m) and emits the node's
  `noise(at, kind)` signal for later listeners.
- **Orbital Uplink**: a row on the requisition menu (1,500 cr, picture fps/v69/strike/uplink.png, falls back to an existing card if not imported).
  It needs no pad: the dish (stand-in model from primitives, MAD tan, solid box collider) stands on a fixed spot (xz -38, 34 near Anvil; a guess).
  1,500 hp; strikes and Amalgam bomb bursts hurt it. Destroyed = the wreck stays and the lance is OFFLINE until it is bought again; a lance already
  falling still lands.
- The explosion standard is the in-tree **CFX-01 gasoline-tanker kit** (fps/v67/survdrop/cfx01/blast.gd, the shot-down Drawbridge "pelican" family),
  one draw call per blast. Headless runs skip the FX unless REACH_STRIKE_FX=on.

## Files
- fps/v69/strike/strike.gd (switch, data, pure rules, hook doors), node.gd (designator, manager, delivery, HUD, Uplink), uplink_factory.gd, uplink.png
- data/v69/strike.json
- tests/v69strike/unit.gd (no level), tests/v69strike/game.gd (desert survival, one arm per run)
- tools/patch_strike_v69.py

## Apply
`python -I tools/patch_strike_v69.py <source_dir> [--check|--revert]`. Four hooks, each must match once or nothing is written; a second apply is refused:
- fps/systems/demo.gd: `Strike.attach(self)` after the arms install; `cmd = Strike.gun_cmd(self, cmd)` just before rifle.tick
- fps/v58/req/cfg.gd: catalogue() appends `Strike.rows()` (the Uplink row)
- fps/v58/req/req.gd: request() sends the Uplink row to `Strike.request_uplink` (after the Marines line)
No .gdextension. Run the import pass once so uplink.png gets its .import (else the row shows the fallback card).
OFF = no node, no slot 3, no row, cmd untouched (gauged: g_off, UNIT-OFF). OLDMODEL put-back: `Strike.force_off()`.

## Red controls (env REACH_STRIKE_CONTROL, gauges only)
nohold, nodrift, free, nocool, nogate, noff, immune, nonoise, gunfires, unitred, leak. Perf-row trigger: REACH_STRIKE_AUTOFIRE="20:missile,40:lance"
(never in play): at each run second a strike lands on the middle of the living Amalgam (Uplink made first for a lance).

## Cloud results (Linux runner, Godot 4.7.2 headless, V68 fold2 tree, V68_PLAY.bat survival env under each row)
See ROWS_CLOUD_2026-12-10.txt. Unit 7/7 (1 pass + 6 reds fail). In-game 19/19 on the first full pass (9 arms PASS, 10 reds FAIL), then the final
fresh-tree pass with the FX on and the autofire row (numbers in the rows file).

## Not done / unchecked
- Not on the PC; no frame-time numbers; not played by Costa.
- Network: request() is the host's door, but joiners are not wired (no survnet message for the ring, countdown or impacts).
- The Uplink is hurt only by blasts (strikes, Amalgam bombs), not by gunfire or shells (VehDmg.splash does not know it). Power cost 4 not modelled
  (no power system in the tree). Survival waves do not yet steer toward the noise (the signal is there for it).
- No crater decal, no new sounds (the CFX kit's own; no strike-specific radio voice: the HUD message line carries the call).
- Passenger-seat designating: not built (first build is on foot only).
- In the cloud the player stood on Firebase Command's roof deck, so the real-ray hold row aimed at the deck 15 m away; a far-sand aim was checked
  through the override rows only.
