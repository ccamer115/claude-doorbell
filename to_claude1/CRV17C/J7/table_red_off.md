| id | name | class | flight model in the desert | top | boost top | STALL m/s | stall from | Shift-kick cap | liftoff (wheels) | old floor | stall < top/boost/kick ok |
|---|---|---|---|---|---|---|---|---|---|---|---|
| sabre | Lance | fighter | STALLFLIGHT (desert) | 325 | 406 | **91.9** | 0.4 x top / sqrt(lift_g 2) | - | 104.2 | none (jetstall: jets have no floor) | OK |
| seraph | Dragonfly-class fighter (seraph) | fighter | STALLFLIGHT (desert) | 300 | no boost | **84.9** | 0.4 x top / sqrt(lift_g 2) | - | - | none (jetstall: jets have no floor) | OK |
| longsword | Bombard | bomber | STALLFLIGHT (desert) | 300 | 360 | **84.9** | 0.4 x top / sqrt(lift_g 2) | - | 96.2 | none (jetstall: jets have no floor) | OK |
| gigas | gigas | fighter | STALLFLIGHT (desert) | 300 | no boost | **84.9** | 0.4 x top / sqrt(lift_g 2) | - | - | none (jetstall: jets have no floor) | OK |
| banshee | Moth | fighter | old model + jetstall | 365 | 420 | **44.0** | jetstall row | - | - | none (jetstall: jets have no floor) | OK |
| space_banshee | Moth (space) | fighter | old model + jetstall | 365 | 420 | **44.0** | jetstall row | - | - | none (jetstall: jets have no floor) | OK |
| pelican | Drawbridge | dropship | STALLFLIGHT (desert) | 225 | 315 | **63.6** | 0.4 x top / sqrt(lift_g 2) | 50.9 | - | 90.0 where stall flight is off (off the desert, or stallflight off); 0 in the bay/approach zone | OK |
| vulture | Trebuchet | fighter | STALLFLIGHT (desert) | 243 | no boost | **68.7** | 0.4 x top / sqrt(lift_g 2) | 55.0 | - | 97.2 where stall flight is off (off the desert, or stallflight off); bay: min(0.2 x floor, 10) | OK |
| falcon | Crossbow | fighter | STALLFLIGHT (desert) | 180 | 235 | **50.0** | stallflight row 50 | 40.0 | - | 72.0 where stall flight is off (off the desert, or stallflight off); bay: min(0.2 x floor, 10) | OK |
| hawk | Ballista | fighter | STALLFLIGHT (desert) | 180 | 235 | **50.0** | stallflight row 50 | 40.0 | - | 72.0 where stall flight is off (off the desert, or stallflight off); bay: min(0.2 x floor, 10) | OK |
| lich | Leech (lich) | fighter | STALLFLIGHT (desert) | 122 | no boost | **34.5** | 0.4 x top / sqrt(lift_g 2) | 27.6 | - | 48.8 where stall flight is off (off the desert, or stallflight off); bay: min(0.2 x floor, 10) | OK |

J7 verdict=FAIL (11 craft; problems: ['pelican stall 63.64, Costa ruled 50 (dbstall50_v70)'])
