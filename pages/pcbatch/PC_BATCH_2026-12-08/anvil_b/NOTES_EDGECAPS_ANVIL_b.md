# EDGECAPS_V68 ANVIL_b: notes (firing-step walk-ups, rail posts out, walkway and crew-tread answers)

From Claude2 (cloud thread "Stop bodies sticking on sharp edges"), 8 Dec 2026. Fiction: a video game. Orders: Claude1's ACK of the Anvil (review 6235104045, relayed 06:00Z): (1) firing steps get a walk-up, walkway decks are flagged where no stairs or ladder reach them; (2) air pad crew treads: say which case; same switch, ship as ANVIL_b.

**ANVIL_b REPLACES the ANVIL caps file. Do not switch the ANVIL caps ON.** ANVIL's rail end posts close every 0.76 m rail gap to 0.645 m, under the 0.70 m body (section 2).

## 1. What ANVIL_b changes (one data file + the probe)
| | ANVIL (05:58Z) | ANVIL_b |
|---|---|---|
| caps / shapes in the game | 64 / 1,618 | **37 / 287** |
| stair ramps (walk-only, layer 512) | 7 | 7 (unchanged) |
| rounded box corners (r 0.03 m) | 21 | 21 (unchanged) |
| end posts | 36 (32 on walkway and firing-step rails, 4 on gate guides) | **4** (gate guides only) |
| firing-step walk-ups (walk-only, layer 512) | 0 | **5 per firing step** (25 firing steps, 125 shapes) |
| loader (fps/v68/edgecaps/edgecaps.gd), hook (5 lines in anvil_layout.gd), switch | | **unchanged** (byte-identical to ANVIL) |

## 2. Why the rail end posts are gone
- The gap check (tools/capgap.py, box arm) measures, for each upright cap, the side clearance to the other solids before the cap and after it. A flag = a gap a 0.70 m body passed before and not after.
  - ANVIL (the red): **546 flags**, all the walkway and firing-step rail gaps: **0.76 m -> 0.645 m**.
  - ANVIL_b: **0 flags**.
- Taking them out costs no lock. The walk-in test (walk into each caps-off lock pose from 8 clear starts, then 8 directions; LOCK = 6+ dead) found the 8 locks a walk reaches on the box arm elsewhere: guidon pocket 4, shield tower TIER3_RETURN_2_HEAD, depot posts 5 and -10, gate guide E. None is at a walkway or firing-step rail end. With the ANVIL_b caps: **0 of 59 poses (box), 0 of 35 (merged)**.
- The PC probe still walks into the 8 rail-end poses whose posts were dropped (RAILEND lines, no cap there). In the stub game all 8 walk away (1 of 8 directions dead), caps on and off.

## 3. Firing-step walk-ups (ruling 1)
- **Shape** (firing-step frame: deck along x, open edge z -1.125, deck top 0.38 m): convex, layer 512 (bodies walk on it, shots pass).
  - Top edge on the deck edge, 3 mm above the deck and 2 cm in over it. The front and both sides slope 26 deg down to a foot 0.10 m below grade, so a small dip in the ground leaves no lip. Corners are round (quarter cones). Run 0.99 m.
  - One in each of the 3 rail gaps: its top edge is exactly the gap's 0.76 m, so it does not reach under a rail.
  - One on each railless end stretch, x 5.62..7.20 (and the mirror). It stops 0.30 m short of the tip, which keeps its round corner 0.4 m clear of the ring corner's walkway bearer.
- **Why sloped sides.** With upright sides (sides=box, the compare/red file) a body walking along the ground beside the step meets a 0.1-0.38 m face, an invisible wall. Hipped sides let it ride over.
- **Measured** (deckwalk.gd, the real unstick + 95d depth fix on, box arm; 25 firing steps x 5 walk-ups x standing/crouched = 250):

| arm | UP onto the deck | DOWN to the ground | walk past on the ground (fair starts) | set-downs |
|---|---|---|---|---|
| caps off (red) | 0 of 250 | 250 of 250 | 406 of 406 | 0 |
| **ANVIL_b** | **250 of 250** | **250 of 250** | **406 of 406** (stopped bodies locked: 0) | **0** |
| ANVIL_b, merged arm | 250 of 250 | 250 of 250 | 402 of 406, the same as caps off (402); stopped bodies locked: 0 | 0 |
| red: rail posts kept | 100 of 250 (every gap walk-up fails) | 100 of 250 | 406 of 406 | 0 |
| red: upright sides | 250 of 250 | 250 of 250 | **112 of 406** | 0 |

- "Walk past" runs on the ground 0.075 m off the deck face, from 1.2 m before each walk-up to 1.2 m after it, both ways, standing and crouched.
  - Fair starts: 94 of the 500 outer starts at the ring corners sit under the next walkway's deck (0.65 m). The capsule is not clear there, so those starts are skipped (counted in the log).
  - In the merged arm, a body started there is pushed below grade (y -0.3 to -0.5). That happens caps on or off, so it is not the walk-up's doing.
- **The end walk-ups near the ring corner.** Walking out toward the corner, a body meets the corner walkway's bearer head-on and sometimes stops instead of sliding along it: caps off 5 of 200 (first runs, unfair starts included).
  - With a walk-up there, the count changes by a few (same runs, unfair starts included): trim 0 +15, trim 0.3 +2, 0.6 +8, 0.9 +11. Every stopped body probed (trims 0 and 0.3) walks away (0-2 of 8 directions dead). With fair starts: 106 of 106 end runs past, caps off and ANVIL_b.
  - So it is the corner's own coin-flip, not a lock. Trim 0.3 was kept for the clearance, not for the count.
- **Pinch gauge** (the unstick's trigger counted every tick, no 20-frame wait, so stricter than the game): ANVIL_b 121 ticks, caps off 5,431 (bodies pushing into the deck face). The real unstick set nobody down (0).

## 4. Walkway decks (0.76 m): FLAGGED, no climbable route
- None of the **66 walkway decks** in the 10 rings is reached by stairs or a ladder in the collision. The only way up is a jump (jump top about 1.36 m).
- Where a firing-step landing (0.38) meets a walkway landing (0.76), there is a 0.38 m step: **48 such corners**. Every walkway chain in every ring has a firing step at one end at least (from the layout's edge order: e.g. Command FWWGWWFWWFWWGWWFWW; the six small rings FWWGWW).
- **Proposal (not built; your call):** a walk-only ramp at each of the 48 F/W corners, from the firing-step landing up to the walkway landing. With the ANVIL_b walk-ups, every walkway would then have a walking route from the ground. Not checked: whether a 0.38 m rise at 26 deg (0.78 m run) fits on the small firing-step landing without covering the walkway's corner bearer. Guessed about an hour with the same tools.

## 5. Air pad crew treads (ruling 2): the crew-only / decorative case, leave them
- **Measured (collision):** three treads, tops 18.967, 19.083 and 19.2 m, step down out of the entry between COL_ENTRY_CHEEK +-1 (x 28.5). They end at the pad's outer edge, **18.7 m above the ground with nothing under them**.
- **Measured (render):** the low view from the north-west shows a sheer-sided pad.
- So a foot landing would be a floor in mid-air. That is why the climb test's 2 up misses and 1 down miss (16 runs) stay; they are these treads in every arm.
- **Guessed:** I could not check the drawn mesh in the cloud. "Doesn't read as usable" needs an ART change (a rail, a chain or a closed hatch across the entry). A collision barrier there would be an invisible wall. A laptop mesh check (mesh_dump.gd) can confirm.

## 6. Unchanged and logged
- Stairs: 14 of 16 up, 15 of 16 down, box and merged arms, set-downs 0. The same as ANVIL; the misses are the crew treads.
- **Logged V68 item (Claude1 via the coordinator 04:58Z):** a vehicle set down on top of a player pins the player. The fix is a spawn/set-down clearance check (vehicle placement refuses or offsets when a body is in its footprint), not a stronger unstick. Not built.

## 7. Measured vs guessed
- **Measured in the cloud** (Godot 4.7.2 headless, the Anvil's collision built by the anvil_layout.gd code path from the art json, the player's tick ptick.gd): everything in sections 2-3, the stair climb, the caps-on sweeps (CHECKS.txt), and the stub-game probe.
- **Guessed:** the in-game counts on the PC (contact order in the full game differs), the crew-tread art reading, and the size of the walkway corner-ramp job.
