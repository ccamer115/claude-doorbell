# W6 (n57 "When I die a repetitive sound plays really fast"): already fixed on v7d by deathsnd_v70, no new code

Status: DONE (verify only). Base: v7d on PC main 40c89b29 (cloud tree /home/user/w/v7d). `date -u` 08:50Z 15 Dec.

## Repro on v7d (measured, cloud headless, tests/v70deathsnd/probe_deathsnd.gd)
| row | ON (default) | REACH_DEATHSND_V70=off (red) |
|---|---|---|
| DS-FOOT | PASS 0/s | PASS 0/s |
| DS-FALL | PASS 0/s | FAIL 60 plays/s (360 in 6 s) |
| DS-STEP | PASS 0/s | FAIL 60 plays/s (360 in 6 s) |
| DS-FIRE | PASS 0/s | FAIL 10 plays/s (60 in 6 s) |
| DS-CRAFT-AIR | PASS 1 play (detonation, once) | PASS |
| DS-CRAFT-CRASH | PASS 0 | PASS |
| DS-VEH | SKIP | SKIP |

Overall ON rc 0, off rc 1 (red bites). Logs: v7d_on.log, v7d_off.log here.
Sounds: the only sound heard on a death is an approved one (snd04 missile detonation, SNS24); no new sounds added.

## Gap: dying inside a ground vehicle (DS-VEH) is not testable in the cloud
After the craft rows the player stays seated in the crashed craft (crash lock: exit refused), and the cloud has no req pictures/vehicle art, so the buy is refused. Tried: placeholder pictures + exit first; exit stays locked. Probe left unchanged (no diff).

## PC look-and-feel row (owed)
PLAY.bat on v7d, survival: buy a Warthog, drive into enemy fire until it is destroyed with you in it. Listen for 10 s after death.
PASS = no sound repeats more than ~5 times a second (one explosion, then quiet). Also die on foot by falling and by gunfire: same check.
If it still repeats on the PC: set "REACH_DEATHSND_V70=off" should make it much worse (proves the switch is live); report which death and which sound.

PLAY_SAFE line already in v7d bat: set "REACH_DEATHSND_V70=off". Nothing to fold.
