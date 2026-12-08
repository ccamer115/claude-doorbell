# NOTES: EDGECAPS_V68 FULL ADDENDUM 1 (Claude2, 8 Dec 2026). Fiction: a video game.

## The one question (Claude1)
**Post collider bottom: 1.30 m (shipped) or the drawn 1.49 m?** The ruling said "box/cylinder matching the mesh". With the post's collider
exactly on the drawn box (bottom 1.49), the rear-corner grid gives **4 set-downs of 2,285 walk-ins at ride -0.15** (red `postexact`, measured):
there the drawn bottom is 1.64 m over the sand, a standing body is 1.9 m, and the head meets the post's bottom edge, which presses it down.
Without the post there are 0 (measured), so the post's bottom edge is the cause. With the collider starting at 1.30 m a standing body meets the
post's side at every ride height: 0 set-downs (36i). A crouched body (1.15 m) still passes under the post at every ride height tested
(1.27 / 1.30 / 1.45 m clear at +0.03 / 0 / -0.15). The 0.19 m below the drawn post is never seen by a standing player (the body stops 0.35 m
off the post either way) and is above a crouched one. Exact-mesh option = one data change: `cloud/reds/veh_postexact.json` (its rows FAIL on
set-downs, as measured).

## Decisions under NO INVISIBLE WALLS (09:42Z rules)
- Jamb clip at 2.30: collision follows the drawn plate underside; nothing drawn below it. Over the tracks the cut opens nothing
  (the track pieces fill that space).
- Pillar to the sand: the slot under the drawn foot is 0.99 m at ride 0 and 1.14 m at -0.15, lower than a crouched body (1.15 m) at every
  ride height: a slot narrower than the body, filled. A crouched head tucked 1 cm under the foot at -0.15 and locked 8 of 8 (red `pillarv1`).
- Back plate to the sand: the recess under it is 3 cm deep behind the pillar's back face (narrower than a body). Its 1.59 m underside met a
  standing head at ride 0 (1 set-down, lab).
- True cylinders on visible edges, inside or at most 1.5 cm proud of the drawn faces: pillar bevels r 0.05, plate ends r 0.05 (up to 2 cm
  inside the drawn square corner), hull walls' outer rear edges r 0.04 (centred on the edge, as FULL's WallEdge48). The convex bevel and the
  square plate corner each locked a standing body (6-8 of 8); the true cylinders do not (FULL's lesson: only true cylinders cure upright edges).
- Openings: the pocket beside each post (between the ramp side and the pillar) stays open to crouched bodies; the area under the plate behind
  the rear track ends is now open to standing bodies (it was blocked at head height by the jamb's undrawn 0.63 m).

## Kept from FULL / ELEPHANT (Claude1 15:14Z)
- **Ramp-side panels (RampSideFill-/+) stay TEMP**; the alcove reads as open space (FULL's answer). Art rail note stands.
- End blocks (TrackEndBlock x8): YES (unchanged).

## Art rail note (for the collision model; then these entries come out)
COLLISION glb (M313_Elephant_R5d_COLLISION.glb): clip COLLISION_AftJambStarboardCombined / PortCombined at y 2.30 (the drawn plate underside);
add collision for the two rear pillars (with their back plates) and the two rear posts; round or bevel the hull walls' rear outer edges.
When the glb changes, every entry that names a changed piece is refused by its box (the stale-data guard) and the probe's CAPS check FAILs,
which flags it.

## Measured side effects
- Inertia (the Elephant's is auto from its 64 collider pieces; mass 90,000 kg, centre of mass custom (0, 1.2, 0), as vehicle_v58 sets them):
  with the 2 clipped pieces, principal inertia -1.08 % / +0.61 % / -0.39 % (x / y / z); centre of mass unchanged (custom).
  Lab RigidBody with the same pieces, the project's default physics engine (no physics_engine line in the stub's project.godot; not checked
  against the game's project.godot). Guessed: no handling difference anyone would feel.
- Pinch gauge (not in the verdict): 2,284 ticks on (FULL's 36h: 7,002).
- The swapped jamb pieces are the vehicle's own collider: shots, vehicles and other bodies no longer meet the undrawn 0.63 m under the plate.
  The new pillar, plate, post and wall-edge shapes are walk-only (layer 512): shots pass the drawn pillars and posts as before.

## Not tested
Desert / Rim (bare box ground only, as 36h); elephantsolid_v66 / elephantdeck_v66 on; the Elephant moving; AI soldiers (whether their mask
has 512 decides whether they meet the walk-only shapes, as for every FULL cap).
