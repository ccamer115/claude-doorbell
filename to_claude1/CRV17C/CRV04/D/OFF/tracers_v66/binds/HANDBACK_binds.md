# J-97 gun binds: FULL table (Costa 16:38Z) - 2026-12-14T16:42Z
Costa 16:38Z (COSTA_J97_FULL_BINDS.md): "Yes let's try both of those changes". This supersedes the 16:32Z look-only diff, which is now in superseded_lookonly/.

## Bind table: 11 binds (data/v66/gunlook.json bind; the reasons are in each kind's _why row and in ../BIND_TABLE.md)
| kind | vehicle | profile | gameplay? |
|---|---|---|---|
| rotary | warthog_lrv | rotary_medium, 14 rounds/s, spin CHAINGUN_BARRELS | **CHANGES GAMEPLAY**: the chaingun takes LMB at 14 rounds/s (switch rotaryfire_v70) |
| salvo | wolverine | salvo_12, 12 tubes MUZZLE_M260_1..12 | **CHANGES GAMEPLAY**: a 12-rocket ripple replaces its AA cannon (switch salvofire_v70) |
| salvo | warthog_rocket | salvo_6_heavy, 4 tubes | **CHANGES GAMEPLAY**: a salvo ripple replaces its own rocket fire (switch salvofire_v70) |
| recoilfeel | scorpion, rhino, grizzly, warthog_gauss | tracked_medium / heavy / heavy / light | look only (spring rock on the main gun) |
| craft | falcon (mg), hawk, pelican, longsword (autocannon) | round class | look only (3D tracers on aircraft guns) |

## Switches (all ON in data)
- tracers_v66, rotary_v66, salvo_v66, recoilfeel_v66: the look, as before.
- NEW rotaryfire_v70 = true. Off makes the rotary look-only: the barrels spin and heat, and the vehicle's own gun fires at today's rate and damage.
- NEW salvofire_v70 = true. Off gives the vehicle's own weapon back, as today.
- A bind row with "look_only": true still keeps the vehicle's own gun.

## PLAY_SAFE lines (these restore today's gameplay and keep the look)
set "REACH_ROTARYFIRE_V70=off"
set "REACH_SALVOFIRE_V70=off"

## Gauge: tests/v66gunlook/g_binds.gd (logs g_binds_*.log)
- ON: PASS on all 9 rows: CRAFT, ROTARY, SALVO, RECOIL, COUNT 11, LIVE, FIRE, PLAYSAFE, plus the overall result.
  - FIRE: warthog_lrv owned LMB 240/240 ticks at 14.0 rounds/s (53 rounds in 4 s). warthog_rocket fired 7 rockets and wolverine 13; both owned LMB.
  - PLAYSAFE: with both lines off, took 0 and rounds 0 on all three. The LRV spin stays 1.0, so the look is kept.
- Red --control=off (look switches off): LIVE, FIRE and PLAYSAFE FAIL.
- Red --control=wide (bind "*" everywhere): CRAFT, ROTARY, SALVO, RECOIL and COUNT FAIL.
- Red --control=nofire (both gameplay switches off): LIVE and FIRE FAIL.
- Red --control=leak (the PLAY_SAFE arm turns off the look switches instead of the gameplay ones): PLAYSAFE FAILs, because spin is 0.
- probe_gunlook (rig probe) ON: PASS (0). SHIP-BOUND checks 11 rows.

## Diffs (base PC main fec5a422; sha in SHA256.txt)
- gunlook4_ON_plus_binds_FULL_on_fec5a422.diff: gunlook4 ON plus the full binds. apply-check is OK on clean fec5a422.
- gunlook_binds_FULL_on_top_of_gunlook4.diff: use this if gunlook4 is already stacked.
- gunlook_binds_FULL_on_top_of_LOOKONLY.diff: use this if the look-only diff was already stacked.

## PC row
GUNLOOK-BINDS, Tue 15 Dec. Drive the LRV and the Wolverine: check the 14 rounds/s chaingun feel, that the Wolverine salvo replaces the AA cannon, and the look of all 11 binds. Then run with both PLAY_SAFE lines off and check that today's guns are back.
Cloud cannot judge: real vehicle models, sound, or damage balance on live targets. The stand-in rigs only measure who owns LMB, the rate, and the rounds and rockets launched.
