# N29 flight velocity audit (F31, Gemini "8 overrides, old_post undoes the BFJetStall result"). Fiction: a video game.
Tree: v7b + K3 + L4 + N10 (8070da40). Result: NO new fix needed; the claim is half right and the real clobber was already fixed (jetkeep_v70, CRV17C F11).

## Order of the velocity writers in fps/vehicles/flight_plane.gd tick (flight state, not takeoff)
| # | layer (VelTrace mark) | writes | when |
|---|---|---|---|
| 1 | base | c.velocity = -nose * plane_speed | always |
| 2 | zkeep2 (S4FixV67.zkeep2_travel) | keeps the HOVER-exit travel, bends it onto the nose | first ticks after HOVER |
| 3 | flyfeel (FlyFeelV65.travel) | boost-turn bleed / slide | FLYFEEL craft |
| - | StallV69.old_pre | remembers the hull BASIS only | stall flight applies |
| 4 | jetstall (BFJetStallV66.tick) | below stall: sink + nose drop (basis) + velocity along path | flight state |
| - | StallV69.old_post | puts the BASIS back (the old rule's nose push); never touches velocity | stall flight applies |
| 5 | boost (BoostV69.flight) | extra push along the nose | boost held |
| 6 | stallflight (StallV69.travel) | replaces the velocity with its own state (weight, lift, drag, thrust, stall), keeps contacts | desert, occupied, flight, bay_scale >= 1, not skipped |
| 7 | landing | supported descent | landing, slow, level |

## Findings
- old_post restores the hull's orientation only. Where STALLFLIGHT applies, jetstall's nose drop is taken back AND its velocity is replaced by
  STALLFLIGHT's own model: both are DESIGNED (Costa 5 Dec ruling: stall flight replaces throttle x top and the old stall rule). Not a bug.
- Where STALLFLIGHT does not apply (off the desert, skipped craft, small bay_scale), jetstall's velocity is the last writer except boost/landing:
  it survives the frame.
- The one real clobber (jetstall rebuilding the velocity on the nose and erasing zkeep2's kept travel) was found by the F11 VelTrace recorder
  and is fixed by jetkeep_v70 (ON).
## Checks run now (cloud, VelTrace recorder, tests/v70veltrace/veltrace_gauge.gd, sabre)
- vt_demo: order base > zkeep2 > flyfeel > jetstall > boost > stallflight > landing; 120 ticks, 0 clobber kinds (only base>stallflight, designed).
- vt_entry: PASS (kept travel reaches STALLFLIGHT, 34.7 deg off nose).
- vt_latent: PASS (detector clean with jetkeep on; its red REACH_JETKEEP_V70=off makes it see zkeep2>jetstall).
## Proposed (not done; a design call): one velocity pipeline would mean deleting the old layers' writes on the desert path = a Rule 14 LIST item,
not a fix. Old layers that never write while STALLFLIGHT applies on the demo path: jetstall velocity, flyfeel travel (desert craft), base.
