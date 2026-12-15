# Costa's next-play checklist (X1, 15 Dec ~09:10Z, cloud; checked against v7d + O1)

One line per landed playtest fix: what to do in game, what "fixed" looks like, and which note it closes. Every item below is ON in v7d. To compare with the old behaviour, PLAY_SAFE.bat turns each one off (env name in the last column).

Order is one survival session: start, walk the base, then the vehicles, then the air.

**Status column:** tick ✓ (fixed), ✗ (still wrong; say what you saw) or ~ (better, but tune).

## Start and the base

| # | do this in game | fixed looks like | closes | status | off switch |
|---|---|---|---|---|---|
| 1 | Start survival and watch the fly-in | **Height:** you start about 40% lower than G21b (about 4.1 km over the ground, not ~6.8 km). **Distance:** you start ~9 km out, crossing into the battle line, with no early countdown kick. | G21b fly-in height (01:58Z), G19 "start twice the distance" | | data only (flyin.json) / REACH_FLYINFAR_V70 |
| 2 | Crash or land roughly in the fly-in | You are not thrown out on foot at a random moment on the sand | G19 flyinstay | | REACH_FLYINSTAY_V70 |
| 3 | Walk the Air Pad, especially the inner-ring seams and the hatch strips | No sinking ~0.25 m into the deck and no getting stuck. You walk over the 11 cm ring steps | n47 | | REACH_PADSEAM_V70 |
| 4 | Walk down the ramp to where the black wall was | No black wall you can walk through. The wall is solid or gone | n54 | | REACH_RAMPWALL_V70 |
| 5 | Die once (let a wave kill you) | No fast repeating sound while the death camera runs | n57 | | REACH_DEATHSND_V70 |
| 6 | Press 3 with no Orbital Uplink bought | **No uplink:** no "need orbital link" message. **In hand:** a designator shows in your hands. **Fire:** the Lance strike fires within 1,500 m. | 02:02Z orbital | | REACH_ORBITALOPEN_V70 |

## Ground vehicles

| # | do this in game | fixed looks like | closes | status | off switch |
|---|---|---|---|---|---|
| 7 | Tortoise: drive it, then try to fire from the driver seat | The driver only drives; the gun works from the gunner seat | n61 | | REACH_TORTFIX_V70 |
| 8 | Tortoise: take the gunner seat | **Default view:** third person on the gun's aim line, like the Bull, not from inside the gun. **V:** the sight on the barrel. | n62 | | REACH_TORTFIX_V70 |
| 9 | Tortoise: lockdown mode | The hull stays on the ground and does not lift off | n75 | | REACH_TORTFIX_V70 |
| 10 | Tortoise: deploy | **The arms are NOT fixed yet.** They are art (model lane). Just confirm the hull behaves | n63 (stays open) | | - |
| 11 | Bison: gunner seat, shoot at something | **Default view:** you see the target, not the back of the gun (Bull's view). **V:** the sight between the two tubes. | n69 | | REACH_BISONCAM_V70 |
| 12 | Bastion: drive it | The Astra R6 hull is drawn and its treads turn as it moves | G21b "treads don't move" | | REACH_BASTIONR6_V70 |

## Air

| # | do this in game | fixed looks like | closes | status | off switch |
|---|---|---|---|---|---|
| 13 | Moth: fly at night or against a dark sky | Engine flames are toned down to the approved (blue Covenant) engine look | n58 | | REACH_MOTHFX_V70 |
| 14 | Moth: fly 2-3 km from Firebase Command while its guns fire | **Base guns:** they fade with distance and are silent past ~1.5 km. **Other craft:** AI/LAN craft guns far away fade the same way. Tell us if 25 m / 1,500 m / -18 dB needs tuning. | n60 | | REACH_BASEGUNSND_V70 / REACH_CRAFTGUNSND_V70 |
| 15 | Any craft: fly into the sandstorm and circle it | The storm is a body in the world. It does not swing round with your camera when you turn | n59 | | REACH_STORMVOL_V70 |
| 16 | Hawkmoth: spawn it on the pad and hold Space | It rises (air start). It does not stick to the terrain and blow up | n64 | | REACH_HAWKFIX_V70 |
| 17 | Sabre: get it to low health and skim the ground fast (~200 m/s) | **No stuck roll:** it no longer locks into a 212 m/s ground "roll". **Damage:** the scrape costs hull by speed, or it crashes. Tune the numbers (10 m, 1.5x, 0.35 hull/s) by feel | n68 | | REACH_SCRAPECRASH_V70 |
| 18 | Crossbow: hover ~2 km from the base | No up-and-down bouncing in hover | n71 | | REACH_HOVERGROUND_V70 |
| 19 | Trebuchet: hover low (under 10 m), then Z into flight a few metres up | Landing legs stay down under ~10 m. They do not go up on their own | n52 | | REACH_GEARLOW_V70 (bat line added W10) |
| 20 | Trebuchet: look at the fans while hovering and throttling | **Spin:** the fans spin. **Throttle:** they ease up and down with it | n74 | | REACH_TREBFAN_V70 |
| 21 | Drawbridge or Trebuchet: cockpit view (V), pitch the nose onto a target, fire missiles | The reticle follows the nose, so you can aim the missiles from the cockpit | 02:06Z cockpit aim | | REACH_COCKPITAIM_V70 |
| 22 | Lance: fly a dogfight near stall speed | **Stall feel:** it should no longer feel like you're barely fighting stall the whole time (stall 75, induced drag 1.2); still less responsive than the Moth. **Firing:** the Lance gun shows no big stutter. | n66, 02:09Z Lance stutter | | REACH_LANCEROW_V70 / REACH_LANCEWARM_V70 |
| 23 | Every craft: open-throttle top speed, then Shift | Top speeds and Shift boosts match your 01:52Z verdicts: Lance 260/300, Bombard 220/250, Moth 280/320, Dragonfly 260/300, Hawkmoth 220/250, Drawbridge 160/200, Crossbow 120/160, Ballista 140/180, Trebuchet 120 (push only). Stalls unchanged | stall rules (01:52Z) | | REACH_STALLREVIEW_V70 |
| 24 | Jets: pull up late / climb too steep | They stall and fall, with no assist and nothing pulling you up (your flight rule). Lance climbs fade sooner at height (push 0.6) | flight rule | | - |

## Not on this list (still open, so not ready to check)

| item | why it isn't here |
|---|---|
| n63 Tortoise arms | model lane |
| n09 / n10 Trebuchet and small MAD flyers sticking on Space, n55 tactical map, n43 shadows, n48 / n53 frame drops, n02 "40 s" number | other threads, refill 32 W1-W9 |
| Moth hover nose-down | your K6 pick |
| Stormfeel hover push | your call, see the waiting table |

**Sources:** each switch's data file and reader in v7d. The PC rows are listed in QUEUE_NEXT/W10_PLAYTEST/W10_ALREADY_LANDED.md, and these checks are the same rows.
