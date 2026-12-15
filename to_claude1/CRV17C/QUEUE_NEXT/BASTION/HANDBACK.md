---
id: BASTION-DRIVER-G21b (Costa 15 Dec 02:04Z, via coordinator)
from: Claude2
status: DONE (two PC rows owed, one Astra art item)
finished_utc: FILL
machine: cloud
weekly_usage: na (not readable from the cloud)
laptop_health: na (cloud only)
---
# Bastion driver seat: all 5 of Costa's bugs fixed behind 4 new switches, all ON; real R6 treads roll

Costa's words (COSTA_BASTION_DRIVER_0204Z.md): "When I was in the driver's seat of the Bastion, I could see through all the floors for some reason. Also, aiming of the main gun wasn't working at all. And I don't know how to lift up the gates. Also, the treads don't move. The chin gun shouldn't be operated by me. It should be operated by a gunner."

## What was done (numbers measured in the cloud unless marked)

| # | Bug | Cause (measured) | Fix (switch, ON in data) | Whose code |
|---|-----|------------------|--------------------------|------------|
| 1 | See-through floors | The helm chase camera sits 137 m from the hull. The greybox cuts its deck zones VIS_HULL__G2..G6 at interior_draw_m = 70 m, so from the helm every inside floor is gone. | bastview_v70: while anyone sits at the helm or the gun seat, the cut zones draw to any distance; back to 70 m on leaving. Draw calls in the seated chase view: off 294, on 266 (no rise). | Ours (bastiondrive helm + greybox cull) |
| 2 | Main gun aim "not working" | Mouse did reach the gun (aim 0 -> 0.75 rad), but the gun stops at its 30 deg arc while the camera kept turning, with no aim mark. It looked dead. | Folded into 5: the gun has its own seat. Its camera looks down the real barrel (0.00 deg off) and stops at the arc. | Ours |
| 3 | Can't raise the gates/ramps | No game code called ramps_down or lift_call (only tests did). | bastramps_v70: R at the helm raises/lowers the bay ramps (HUD names the key). On foot, E in the bay or near a ramp foot: "E · Raise/Lower the bay ramps". At a lift landing: "E · Lift to <stop>" / "E · Call the lift". | Ours |
| 4 | Treads don't move | G21b draws the greybox (no tracks). R6 was not bound anywhere. | bastionr6_v70: the R6 Bastion_LOD0.glb is drawn on the greybox HULL body (greybox hull pictures hidden, GB3 collision/pivots untouched: 1,886 shapes before and after). Each of the 6 pods (3 per side) gets its own ground speed from the helm's speed and turn rate (differential: port slower in a port turn), its 11 wheel bones turn travel / radius about +X (radius from the crawl clip: 0.98 m), and its 61 shoe bones slide round the belt loop (38.0 m) by the same travel (BAA01 belt_drive rule). | Astra R6 binding (our loader + driver) |
| 5 | Driver runs the chin gun | The helm pilot owned TURRET_MAIN. | bastgunner_v70. RULING written down: the driver drives only. The single main gun (TURRET_MAIN) belongs to a gunner seat on the gun deck behind the barbette (E "Man the Bastion's main gun"). When the seat is empty, a crewless AI gunner works it (beetle > vehicle > soldier, 1,400 m, line of sight checked). The flak guns stay crewless AI (bastionaa). | Ours |

## Where it is
- CRV17C/QUEUE_NEXT/BASTION/: this file, BASTION_SEAT_on_v7n_77e2ec6c.diff (all 4 switches, gauges, film scripts), patches/, PLAY_SAFE_lines.bat (4 lines), logs/, films.
- Films: BASTION_SEAT_fixes_greybox.mp4 (floors, R ramps, gunner seat sweep + fire), BASTION_R6_treads.mp4 (forward, pivot, reverse on the real R6).
- Base: v7n 77e2ec6c = 11273cdc + v6 fce9b2ab + CRV-05 NEXT10. On plain v6 the diff applies except swreg.json (merge the 4 entries by key) and docs/v70_switches.md (rerun swdoc write).
- Art: the R6 glb is gitignored; the build needs it at assets/v70/bastion_r6/Bastion_LOD0.glb (sha ba10d715). Without it bastionr6 leaves the greybox drawn (no error).

## Checks run
- Gauges ON, all PASS (tests/v70bastseat/run.sh <part>; exit from the verdict line because the cloud aborts at shutdown, base too): bastview (BV-ZONES/SEATED/LEFT), bastgunner (BG-DRIVER 0 deg 0 rounds, BG-SEAT 20->20.0 and 90->30.0, BG-EXIT, BG-AI 12 rounds in 15 s at a grunt 300 m off the bow), bastramps (BR-KEY, BR-ENTRY, BR-LIFT gantry gate open), bastionr6 on the real glb (R6-NAMES 33+33 wheels, 366 shoes; R6-HULL; R6-PIVOT port -6.47 / stbd +6.47 rad; R6-FWD 12.5 m -> 12.78 rad both sides = d/r; R6-REV both negative). The stand-in (66 named nodes) arm passed too before the glb landed.
- Reds (env =off), each FAILs with exit 1: logs/red_*.log.
- PC5 rows on this tree: drive D1-D8 PASS (D5 now checks the pilot fires 0 rounds), flak A1-A2 PASS, path N1 (3 of 6 points through the bay) + N2 (ends on deck A, y 14.10) PASS after a cloud nav bake. N3/N4 squad walk FAIL in the cloud only because the Marine models are not in the cloud (0 Marines spawn): PC row.
- Found and fixed a lying gauge: the old nav part hit a SCRIPT ERROR (no desert nav) and still printed PASS; it now stops with exit 3.
- 2 cm row (R6-FLOOR, real glb): FAIL. 13,661 walk-floor points on the hull, 8,406 within 2 cm, 5,255 over. The R6 picture's floors sit ABOVE the GB3 walk floors (feet sink): gunwale decks +10 to +25 cm, bay floor +7 cm, citadel roofs +3 to +5 cm, worst 0.50 m. Per-shape table logs/r6floor_real.log. This is the art, not our code; the collision is GB3's and does not move.
- Gates on the tree: swreg, dupkeys, flagdoc, rmflag, exledger, covmap, growscan, u5scan, deadcode, upkeep, v70hdr, swdoc, warnscan (0 new), playsafe_gate (all 4 new OK; hitfill_v70 = the known exemption) all GREEN.

## Frame cost
- bastview: draw calls seated 266 on vs 294 off (cloud llvmpipe, same view).
- bastionr6: draw calls from the same camera R6 FILL vs greybox FILL (+FILL). Treads tick FILL ms max (cloud). PC frame row owed (draw ceiling check, and LOD1/LOD2 of the R6 if the PC row asks: not in the drop; PC copy item).

## Ready to fold in on the PC?
1. Apply the diff on the stack; copy Bastion_LOD0.glb to assets/v70/bastion_r6/.
2. Add the 4 PLAY_SAFE lines. 3. Run tests/v70bastseat/run.sh for bastview, bastgunner, bastramps, bastionr6; then tests/v70bastion parts. 4. Frame row with the R6 drawn.

## Questions / blockers (max 3)
1. R6 floors are 3-25 cm above the GB3 walk floors. Astra fix the art, or raise GB3 walk to the art? (Keeping GB3 as asked; ships ON as is.)
2. A visible Marine in the gunner seat when the AI works the gun: follow-up, not built.

## Proposed next job
Track shoe slap/ground contact per pod (pod transforms from the presentation solve) and the R6 turret/barrel bones following TURRET_MAIN.
