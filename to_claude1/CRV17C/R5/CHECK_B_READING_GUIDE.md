# Reading guide for the 2:45 pm Check B and the 6 pm hand check (one page each part)
Claude2, cloud, 13 Dec 2026. v2, 18:56Z: split per Claude1's R5 fix. Fiction: a video game.
To turn anything off, use the one line from the field guide (O3).

# PART 1: CHECK B, 2:45 pm (main only: be98dcaf + the Check B stage)
Check B does NOT have v3, the cut add-ons, C12 or the wreck fix. Those land in the 5 pm cut, so judge them in Part 2.
**CONFIRMED against the PC runner's Check B switch list** (checkB_switches_G16c.tsv, sha 895bc986, main be98dcaf, stage G16c_2026-12-13_1328, checked 18:59Z):
- The only V70 switch that is ON in PLAY.bat is shellair (not set in PLAY.bat, so it takes its data default of ON; PLAY_SAFE sets it off).
- The other V70 names in the list (buynew, buyold, engoff, netring) are older ones that keep their usual setting.
- REACH_N18_V70 (the storm fix) is not set in PLAY.bat, so it stays at its data default of OFF. PLAY_SAFE.bat sets it off explicitly (Claude1's correction, 18:59Z). That line is not in checkB_switches_G16c.tsv sha 895bc986, so the tsv lags the bat.

| What's on (expected) | Look for (10 s) | Wrong if |
|---|---|---|
| Bull shells hurt aircraft (shellair, CONFIRMED in the list) | 2 shells into a parked or hovering Trebuchet | the bar barely moves (about 70 -> 57 after 5 shells, the old way), or one shell kills it. Right is about 70 -> 50 -> 30, down on the 4th |
| Everything already in main before today (flight, fly-in hint, LAN polish, liftoff trim) | play as usual | anything that worked at the last build now behaves differently |

**OFF in Check B, so don't judge it:**
- The bigger storm fix (n18 04F is on be98dcaf, default OFF). The storm behaves as before.
- Wrecks: they still bounce (the fix is in the 5 pm cut).
- Everything in Part 2.

**Careful with PLAY_SAFE in Check B:** it turns off 52 switches. Most are older flight and vehicle features from V66 to V69 (stall flight, boost, fly-in, hover trim, tilt safety, ship collision, wreck rest, smoke and more), not just today's work. A problem that goes away in PLAY_SAFE may come from an older feature. To test today's change alone, set only `REACH_SHELLAIR_V70=off`.

# PART 2: THE 5 PM CUT GUIDE, for the 6 pm hand check
The 5 pm cut = main + v3 + the cut add-ons + the wreck fix. For each thing that is ON, the 10-second look and the sign it is wrong.

## Flying
| What's on | Look for (10 s) | Wrong if |
|---|---|---|
| Drawbridge stall at 50 m/s | ease off the throttle in level flight | it stalls near 64 m/s as before, or it never stalls |
| Jets keep their drift out of hover | Lance or Bombard: drift sideways in hover, switch to flight | it snaps onto its nose line |
| Boost look (Bombard, Moth) | hit boost, look from behind | no flame, or the flame stays on after you let go |
| Lance cannon hits on time | fire the Lance cannon at a target | hits land late or miss what the tracer touched |
| Fly-in / first take-off | first play after a fresh start | a freeze of a second or more |
| Smooth turns in open air | hard rolls and turns high up | any jerk or stop mid-turn in open sky |

## Ground and combat
| What's on | Look for (10 s) | Wrong if |
|---|---|---|
| Bull shells hurt aircraft (already in Check B) | 2 shells into a Trebuchet | the bar barely moves, or one shell kills it |
| Wrecks settle | crash a Sabre, then a medium craft | wrecks bounce high (more than a couple of metres), sink, or freeze in the air |
| Your vehicle's shadow | drive in daylight | no shadow, or the fps drops when you get in |
| Far soldiers can be hit | shoot a runner about 350 m out | hits land behind the body |
| Turrets skip dead targets | watch a corner turret after a kill | it keeps firing at the body |
| Chase camera | back the vehicle against a wall, then drive off | it sticks or clips through the wall |

## Survival, fortress and loading
| What's on | Look for (10 s) | Wrong if |
|---|---|---|
| Loading screen waits for real progress | the desert load | it sits for minutes on the PC (it should lift when loading is done, as before) |
| Waves keep coming | the minutes after the storm (about 15:25) | a long quiet gap with nobody arriving |
| Firebase turrets on a joiner's screen | from the joiner, watch an air wave | the turrets are silent, or their missiles fly straight |
| Bomb bursts, wreck smoke, the map | a bomber run; open the map with many vehicles | a stutter on the burst or when the map opens; odd smoke |
| Pause menu | open it | the "Old hover controls" box shows twice |

## With a friend on LAN
| What's on | Look for (10 s) | Wrong if |
|---|---|---|
| Respawn without snapping back | the joiner dies from its own crash, then respawns | it snaps back to the death spot, or can't be hit after respawn |
| Rejoin gets your own body back (also right after joining) | the joiner quits and rejoins at once with the same name | it comes back as "Name 2" with a new body |
| A friend's vehicle can't pass walls | the joiner drives along walls and over bridges and ramps | rubber-banding on normal ground or bridges |
| Vehicles and Elephant on the joiner | the joiner watches the host's Elephant deploy | the vehicle is invisible, frozen, or in the wrong state |
| Finding the host | the joiner starts with no address | it doesn't find the host on the LAN |
| Arriving while the host flies | the host is airborne when the friend joins | the friend hangs frozen in the air |
| Taking the same seat | both press E on the same seat | they swap or get thrown out |

## Nothing to see
These are working right if you notice nothing: crash guards, safe saves, the friend-build file check, net hardening, and the frame-time savings for big fights, long shots, soldiers standing still and far motion.
- **Wrong if:** a new crash, a save that won't load, or a stutter that wasn't there before. First test: PLAY_SAFE.bat. If the problem goes away there, turn items back on half at a time.

## OFF in this cut, so don't judge it
- The bigger storm fix (it will be tried at the dry run).
- Pre-warming the survival craft looks.
- The respawn hold under packet loss (Monday).
- The Low/High graphics setting.
- Open city doors and windows (another thread).
