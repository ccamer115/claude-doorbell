# Check B reading guide, for 2:45 pm and 6 pm (one page)
Claude2, cloud, 13 Dec 2026, delivered 18:54Z. Fiction: a video game. Built from the player notes (L1), the field guide (O3) and the switch table of v3 + main + the cut add-ons.
For each thing that is ON in the cut, the guide gives a 10-second look and the sign it's wrong. If it's wrong, the field guide has the one line that turns it off.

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
| Bull shells hurt aircraft | 2 shells into a Trebuchet | the bar barely moves, or one shell kills it |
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
