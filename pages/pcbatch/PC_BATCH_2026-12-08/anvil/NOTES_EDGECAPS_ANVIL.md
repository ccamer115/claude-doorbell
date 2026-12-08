# NOTES: EDGECAPS_V68 Anvil (Claude2, 8 Dec 2026). Fiction: a video game.

Everything below was measured in the cloud on the Anvil's own collision: the real `anvil_layout.gd` code path builds it from `data/v66/desert/anvil_collision_art.json` (boxes, or the V67 merged chunks), with the real `edgecaps.gd`, and the player's own tick (`ptick.gd`: accel 48, gravity 18, snap 0.5, 45 deg, radius 0.35, stand 1.9 m at 4.5 m/s, crouch 1.15 m at 2.4 m/s, no step-up). Nothing here ran in the real game; rows 22-24 do that.

## 1. Stairs: no Anvil flight could be walked up
- **Cause (measured):** the art collision builds each stair as one box per tread, and the player has no step-up.
  - Lab (stairlab.gd, box stairs): the player climbs a box riser up to 0.10 m and stops at 0.11 m. Theory: 0.35 * (1 - cos 45) = 0.1025 m.
  - Anvil risers: Command 0.198-0.20 m (6 flights), reactor 0.14 m (1), air pad crew treads 0.116 m (1).
  - Result (anvil_climb.gd, 8 flights walked standing and crouched = 16 runs): **up 0 of 16** with caps off.
- **Fix:** one walk-only ramp per flight (convex, layer 512, so bodies walk on it and shots pass through to the treads).
  - The ramp lies on the nosing line + 5 mm, is 0.12 m thick, starts on the floor in front of the first tread, and is no wider than the narrowest tread.
  - Feet float at most 0.205 m above a tread's back edge (one riser). At each nosing they float 5 mm. That is the usual stair ramp in games.
  - Result: **up 14 of 16, down 15 of 16** runs (all 7 ramped flights up and down, standing and crouched), on both collision arms. Real unstick, switch 95d on: set-downs 0, pinches 0.
- **No ramp on the air pad crew treads (WALK_CREW_TREAD, 2 flights):** no floor lies under their foot. They are reached from the top only, so a ramp would be a floor in the air (NO INVISIBLE WALLS). They are the 2 up misses and the 1 down miss, the same with caps off.
- **No ramp on the Command's basement flight (COL_STAIR_-4, from -4 m up to 0 m):** it lies under the desert ground in the cloud world. In the game the terrain should cover it too (guessed; not checked in the game).
- **Without 95d:** the V61 unstick test reads the touch at each ramp foot as "inside" for one tick (8 pinches in the climb; 0 set-downs, since unstick waits 20 frames). With unstickdepth_v68 on: 0. So fold 95d first.

## 2. Edge locks: a body touching an upright edge stops dead
- **Sweep (edge_sweep.gd):** round every upright sharp edge, a body stands tangent to it at 24 headings every 0.4 m (standing and crouched), then walks along it. A spot that cannot move is marked.
- **Confirm (lockwalk.gd):** from each marked pose, 8 bodies walk 0.5 s each in 8 directions. A confirmed pose = 6 or more of 8 directions dead (moved under 5 cm), head clear. Marks over-report, so only confirmed poses count.
- **Walk-in (whyblock.gd locks=):** the sweep places bodies (up to 2 cm into a shape), so a confirmed pose may be one no walk reaches. For every confirmed pose: from each of 8 starts 0.3 m out where the full capsule is clear, walk back into the pose for 0.4 s, then test 8 directions from where it stopped. A walk-in LOCK = 6 or more dead. This is the number that matters for a player.

| arm | what | caps off | caps on | caps moved 100 m away (control) |
|---|---|---|---|---|
| boxes (V67 default) | sweep: spots / marks / confirmed | 84,403 / 762 / **59** | 168,008 / 276 / **1** (spots stepped out of the caps, see below) | 84,809 / 756 / **55** |
| boxes | walk-in LOCKS, from the 59 caps-off poses | **8** (4 guidon pocket + 4 edges) | **0** | **8** |
| merged chunks (anvilcollmerge_v67) | sweep: spots / marks / confirmed | 84,582 / 270 / **35** | 168,186 / 228 / **0** | not run |
| merged | walk-in LOCKS, from the 35 caps-off poses | **7** | **0** | not run |

- **The 4 edge locks a walk reaches (caps off):** shield tower TIER3_RETURN_2_HEAD, vehicle depot service wall posts 5 and -10, titanium gate guide E. Plus the guidon pocket (4 poses, section 3).
- **Caps-on sweep, done fairly:** a cap sits on its edge, so a spot tangent to a capped edge starts inside the cap. The first caps-on sweeps skipped such spots (245 marks, 0 confirmed, box arm), which leaves exactly the capped edges untested. The sweep now steps such a spot out along its heading (1-10 cm) until it is clear, so every capped edge is tested against its cap (168,008 spots, twice the caps-off count, because thin rails now get spots on both sides).
- **The 1 caps-on confirmed pose** (air pad ring, titanium wall east tip, on the walkway landing at 0.76 m): the sweep put the body 1.1 cm into the wall's web. Walking into that pose from the 4 clear sides never locks (0 of 4), with caps or without. A placement artifact, not a lock.
- **Where the sweep confirms poses (caps off, box arm):** 27 upright edges of 10 pieces.
  - Buildings: Command guard ends (2), vehicle depot service wall posts (2), barracks guidon pole (1), research dome tier (1), reactor columns (2), shield tower door jamb and returns (3), sensor tower chords and front (7).
  - R4 kit: walkway rail ends (WALK_RAIL 0-3, RAIL_HIGH 1 and 3), titanium gate guides (E and W), the titanium wall's west tip web.
  - The merged arm locks only at the buildings: its kit pieces are merged into chunks, so the rail ends behave differently.
- **Control:** with the 64 caps moved 100 m away (same shape count, so the same contact-order effects), the locks stay: 55 sweep poses, and the same 8 walk-in locks. So the caps fix the locks by being on the edges, not by changing contact order.
- **Fix:** 57 upright cylinders.
  - 21 box corners: r 0.03 m, the box's full height.
  - 36 end posts on both ends of every walkway and firing-step rail and every gate guide: r = t/2 * sqrt2 + 1 mm (the GB3c rule; 0.0576 m on the 0.08 m rails, 0.068 m on the guides).
  - Every cap is on every copy of its piece (the kit pieces repeat round 10 rings).
- **How far a cap stands out of the drawn shape (NO INVISIBLE WALLS):** corners 3 cm; rail posts 5.8 cm past the rail's end and 1.8 cm past its sides; gate guides 6.8 cm. No opening narrows by more than that.

## 3. The guidon pocket (barracks GUIDON_POLE)
- With caps off, 4 confirmed poses at the guidon pole, and a walk-in reaches all 4. The body stands on the guidon plinth between the pole and the OPS sill. They are 0.62 m apart, under the body's 0.70 m, so it is a pocket the body cannot pass through; only back out is free, as the walls allow.
- With the corner cap on the pole: 0 sweep poses and 0 walk-in locks there. The PC probe still skips this pose (it prints why), because in a pocket "only back out" is the walls, not a lock.

## 4. Known gaps, logged, not changed
- **Walkways and firing steps need a jump.** The R4 kit collision has no steps up to the walkway decks (top 0.76 m) or the firing-step decks (0.38 m); the landing pieces are flat at deck height. The player gets up by jumping (jump top about 1.36 m). Adding steps is an art change, so this job leaves it.
- **A vehicle set down on top of a player pins the player** (logged V68 item, Claude1 via the coordinator 04:58Z): fix = a spawn/set-down clearance check (vehicle placement refuses or offsets when a body is in its footprint), not a stronger unstick. Not built.
- **The desert wall line** (walline.gd, not part of the Anvil): 11 confirmed poses at one Vertex3 box corner (0.58 x 2.29 x 0.58 m), and a walk-in locks at all 11 (on a stand-in ground; cloud/app_walls_off.log). It needs its own hook in walline.gd. Next in this thread.

## 5. Measured vs guessed
- **Measured (cloud):** everything in sections 1-3, the stub smoke of probe_anvil68.gd (on PASS both arms; red FAIL: CAPS 0/1618, STAIRS 0/14, LOCKS 2/30, 13 set-downs), the hook patcher (apply then remove is byte-exact on LF and CRLF), and #95 loader regression (probe_loader95 lines identical).
- **Guessed:** the in-game LOCKS count in the red row 23 (contact order differs in the full game), and in-game timing.
