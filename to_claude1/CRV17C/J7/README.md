# CRV17C J7: stall table for every craft on the stack, with dbstall50_v70 (Drawbridge 50 m/s)
Claude2 cloud, 13 Dec 2026 ~18:05Z. Base main 8d973774 + CRV17B/00 switches + B5 stall50. Fiction: a video game. No patch: a check only.

## Result: PASS
Every craft's stall speed is below its top speed, below its boost top, and above its own Shift-kick cap. With dbstall50_v70 the Drawbridge is 50.0.
The old 90 m/s floor is the Drawbridge's only (0.40 x 225). It applies only where stall flight does not fly the craft:
- off the desert (stallflight desert_only 1: the hangar and space)
- with stall flight off
In the bay or approach zone a dropship's floor is 0. Jets have no floor at all (jetstall).

## How it was made (generated, not by hand)
- `stall_table.py <tree> [on|off]` reads the tree's data: bfflight air table, stallflight rows, jetstall rows, freefall lift_g and stall_deg, slice_flight class and floor_frac, boost, rolltakeoff and dbstall50.
- It applies the game's own formulas: stallflight own_stall_mps / stall_mps, the jetstall stall, floor_mps, and rolltakeoff liftoff_mps.
- `table_on.md` is the result. `table_red_off.md` is the red control (dbstall50 off): the Drawbridge goes back to 63.6, so it FAILs on purpose.
- Engine read-back (`engine_stall_readback.log`): the real STALLFLIGHT code computed the same stall speed as the table for Crossbow 50.0, Trebuchet 68.7, Lance 91.9, Bombard 84.9 and Drawbridge 50.0.
  These come from tests/v69stallflight/stallflight.gd --arm=slowlevel --craft=<id> --top=<table top>. Only the "stall speed" value is used from those runs; their level-flight verdicts were run at the wrong asked speed and should be ignored.

## The table (stall flight = the desert model; speeds in m/s)
| id | name | class | flight model in the desert | top | boost top | STALL m/s | stall from | Shift-kick cap | liftoff (wheels) | old floor | stall < top/boost/kick ok |
|---|---|---|---|---|---|---|---|---|---|---|---|
| sabre | Lance | fighter | STALLFLIGHT (desert) | 325 | 406 | **91.9** | 0.4 x top / sqrt(lift_g 2) | - | 104.2 | none (jetstall: jets have no floor) | OK |
| seraph | Dragonfly-class fighter (seraph) | fighter | STALLFLIGHT (desert) | 300 | no boost | **84.9** | 0.4 x top / sqrt(lift_g 2) | - | - | none (jetstall: jets have no floor) | OK |
| longsword | Bombard | bomber | STALLFLIGHT (desert) | 300 | 360 | **84.9** | 0.4 x top / sqrt(lift_g 2) | - | 96.2 | none (jetstall: jets have no floor) | OK |
| gigas | gigas | fighter | STALLFLIGHT (desert) | 300 | no boost | **84.9** | 0.4 x top / sqrt(lift_g 2) | - | - | none (jetstall: jets have no floor) | OK |
| banshee | Moth | fighter | old model + jetstall | 365 | 420 | **44.0** | jetstall row | - | - | none (jetstall: jets have no floor) | OK |
| space_banshee | Moth (space) | fighter | old model + jetstall | 365 | 420 | **44.0** | jetstall row | - | - | none (jetstall: jets have no floor) | OK |
| pelican | Drawbridge | dropship | STALLFLIGHT (desert) | 225 | 315 | **50.0** | dbstall50_v70 (Costa 13 Dec) | 40.0 | - | 90.0 where stall flight is off (off the desert, or stallflight off); 0 in the bay/approach zone | OK |
| vulture | Trebuchet | fighter | STALLFLIGHT (desert) | 243 | no boost | **68.7** | 0.4 x top / sqrt(lift_g 2) | 55.0 | - | 97.2 where stall flight is off (off the desert, or stallflight off); bay: min(0.2 x floor, 10) | OK |
| falcon | Crossbow | fighter | STALLFLIGHT (desert) | 180 | 235 | **50.0** | stallflight row 50 | 40.0 | - | 72.0 where stall flight is off (off the desert, or stallflight off); bay: min(0.2 x floor, 10) | OK |
| hawk | Ballista | fighter | STALLFLIGHT (desert) | 180 | 235 | **50.0** | stallflight row 50 | 40.0 | - | 72.0 where stall flight is off (off the desert, or stallflight off); bay: min(0.2 x floor, 10) | OK |

## For Costa
- **Drawbridge Shift kick:** with the 50 m/s stall, the HOVER-to-FLIGHT Shift kick now stops at 40 m/s, not 51 (80 % of the stall speed). After that you dive for the last 10 m/s, not 13.
- **Slowest level flight:** about 60 m/s, down from about 70 (B5 gauge).
- **The Drawbridge, Crossbow and Ballista now all stall at 50.** The Trebuchet is 68.7 and the Leech 34.5 (both derived from their top speeds; no ruling).
- **Note:** the slice_flight class table lists only seraph, sabre, longsword, pelican and the Amalgam spirit. The Trebuchet, Crossbow, Ballista and Leech fall into "fighter".
  That changes only the old-model floor (0.40 x top) off the desert, where their old floor would be 97 / 72 / 72 / 49 m/s. It has no effect in the demo.
