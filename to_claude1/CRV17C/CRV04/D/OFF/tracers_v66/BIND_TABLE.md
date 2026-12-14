# J-97 gun look bind table (Costa 16:18Z 14 Dec via Claude1: ON WITH BINDS). Written 2026-12-14T16:27:21Z, cloud, base fec5a422.
Rule: tracers on aircraft guns only; rotary only on real multi-barrel guns; salvo only where a weapon really fires in salvos; recoil feel on cannons and heavy guns.
Data: data/v66/gunlook.json "bind" (each kind carries a _why row). Gauge: tests/v66gunlook/g_binds.gd checks the rule against each vehicle's own data.

## Bound (11)
| Vehicle (id) | Effect | Profile | Reason |
|---|---|---|---|
| Falcon / Crossbow (falcon) | tracers (craft) | mg | aircraft light nose gun on the craftguns path |
| Hawk / Ballista (hawk) | tracers (craft) | autocannon | aircraft ground-attack gun |
| Pelican (pelican) | tracers (craft) | autocannon | aircraft chin gun |
| Longsword / Bombard (longsword) | tracers (craft) | autocannon | aircraft fighter cannon (in space it keeps its own nuke branch) |
| M12 LRV Warthog (warthog_lrv) | rotary | rotary_medium, spin CHAINGUN_BARRELS | its chaingun has a turning barrel cluster on the model |
| M12R Rocket Warthog (warthog_rocket) | salvo | salvo_6_heavy, 4 tubes | 4-tube rocket pod; Costa's salvo pick |
| M9 Wolverine (wolverine) | salvo | salvo_12, 12 tubes | 12-tube M260 missile pod; 12 so the ripple matches the tubes on the model |
| Scorpion (scorpion) | recoil feel | tracked_medium | main tank cannon; Costa's "stronger" medium pick |
| M145D Rhino (rhino) | recoil feel | tracked_heavy | heavy tank, heavy cannon |
| M850 Grizzly (grizzly) | recoil feel | tracked_heavy | heavy tank, twin cannons |
| M12G1 Gauss Warthog (warthog_gauss) | recoil feel | tracked_light | gauss cannon on a light hull |

## Checked and left unbound
| Vehicle (id) | Why not |
|---|---|
| Trebuchet / Vulture (vulture) | its nose gun and missiles run through vulguns/chingun, with their own J-50 r3 tracer that Costa approved. They don't go through the craftguns hook, so they keep that look |
| Lance (sabre), Drawbridge | have their own guns and FX (J-50 r3 tracer, Lance plasma); not on the craftguns path |
| Moth / Banshee, Dragonfly / Seraph, Cicada / Phantom, Spirit (Amalgam craft) | plasma bolts, not tracer rounds |
| Elephant (elephant) | one muzzle (MUZZLE_M41), no barrel-cluster part in its data: not proven rotary; a gun on an 18 m hull would not rock it |
| Badger (cobra) | cannons, but its legs were locked by Costa (R9/R10, no clipping), and a hull rock could bring clipping back |
| Titan Beetle (scarab) | Costa: "as long as the titan beetles don't change" (J-80 rule) |
| Ghost, Ghost R3, Prowler, Shadow, Spectre, Chopper (Amalgam) | plasma bolts or twin fixed guns: not rotary, not salvo, not cannons |
| Wraith, Wraith R5, AA Wraith, Revenant, Locust (Amalgam) | plasma mortars or beam: no recoil shove, no tracer rounds. The AA Wraith's 9 muzzles fire plasma, not rockets |
| Gungoose, Gungoose R5 | twin fixed guns, not rotary |
| Mongoose, Mongoose R5, Troop Warthog, Siltback | no weapon |
| All ground vehicles, bolt and coax | tracers are aircraft guns only, so ground rounds keep their old look |

## Gameplay notes for the look row
- Rotary and salvo take over the bound vehicle's LMB gun.
  - LRV: rotary_medium fires 14 rps at 18 soldier / 10 vehicle damage, after a 0.4 s spin-up. Before, it was 8 rps twin bolts.
  - Rocket Warthog: 6 heavy rockets, 0.2 s apart.
  - Wolverine: 12 rockets on LMB. Its single AA cannon main gun is replaced.
- All of these numbers are the J-97 profile GUESSes that Costa picked on 29 Nov.

## PLAY_SAFE
set "REACH_TRACERS_V66=off" / set "REACH_ROTARY_V66=off" / set "REACH_SALVO_V66=off" / set "REACH_RECOILFEEL_V66=off" (already in the full bat since 15:12Z)

## PC look row (owed): GUNLOOK-BINDS, Tue 15 Dec PC slot
Drive each bound vehicle once in the desert. For each, record a phone clip with a view from behind the shooter:
- Falcon, Hawk, Pelican and Longsword nose-gun tracers.
- The LRV chaingun spin-up, and the barrels must turn.
- Rocket Warthog and Wolverine salvo ripples.
- Scorpion, Rhino, Grizzly and Gauss Warthog hull rock on firing.

If any one looks wrong, take its bind row out. That is a data line only; the switch stays ON.
