# EDGECAPS_V68 ELEPHANT RISER: notes (measured vs guessed)
Claude2, 9 Dec 2026. Fiction: a video game.

## a) The wedge (data only: vehicles_v68.json entry "PlatformRiserWedge"; built by cloud/lab/make_riser.py from c76a8078)
- Where (measured from the collision pieces, cloud/lab/riserbox.gd): the bay floor piece (x +-6.195, top y 1.481) meets the platform piece
  (x -4.465..4.465, y 1.49..1.59, rear face at z -1.765, file frame) in a 0.109 m riser. Route 14 stopped in front of it at (0.0, 1.48, -2.02), 1 of 8 dead.
- The cap: ONE convex piece, walk-only (layer 512, like toewedge_v66 and the other caps), across the platform's full width x +-4.465, from the floor at
  z -2.115 (toe flush at 1.481, base 6 mm inside the floor) up to the platform's top edge at z -1.765 (y 1.59): 0.35 m deep, 17.3 deg. It fills only the
  corner in front of an 11 cm step; nothing is added above the drawn platform top or beside it (the platform's sides are untouched). Rounds and other
  bodies never see it (layer 512). Look: a walking player rises over 35 cm instead of at the step (at most 11 cm over the drawn floor, at the step's foot).
- Checked in the cloud (riserlab.gd): the walk surface reads 1.481 -> 1.59 over z -2.115..-1.765; CAPS 56 of 56 built.

## b) The one set-down in 36j: the -x rear pillar, not the wedge (measured; cause GUESS)
- 36j printed "unstick set-downs 0 (+ ..., pillar/post walk-ins 1)": during POSTS (bodies walk at each drawn rear pillar/post from 16 directions,
  32 at once), one body was set down at (-7.20, 0, -13.15), against the -x pillar's flat west face (x -6.85, mid-face).
- Not the wedge (11 m away): POSTS alone (ground=9 ends=0 rear=0 routes=0) gives the same set-down with ADD1's own file and no wedge
  (posts_only_add1_file.log), with this file (posts_only_riser_file.log) and with this file and the wedge taken off (posts_only_riser_file_nowedge.log).
  In full runs it shows or not depending on what ran before (the cloud's full redwedge run had 0, the PC's 36i at 02:34Z had 0).
- The body walking straight in from the west alone (2 bodies, standing and crouched, 150 ticks pressed on the face, contact normal (-1, 0, 0)) is
  never set down. GUESS: one of the bodies arriving at an angle slides along the face to the same spot and ends a little deeper than the
  unstickdepth touch limit (5 mm), so the real unstick moves it. A standing player set down against a flat wall is "NOT OK" (Claude1, 8 Dec):
  a new V68 item, not built here. The ADD1 gate counted it in "unstick set-downs"; the probe now names it on its own ("pillar/post walk-ins")
  so a PC FAIL says where it came from. It still fails the row.

## c) ROUTES is a hard line now
Every route must arrive: a route that stops on drawn geometry prints "-> STOPPED (fails ROUTES: every route must arrive)" and fails the row,
like a locked one ("-> LOCKED (fails ROUTES)"). The verdict reads "ROUTES standing a of 14, crouched b of 14 (LOCKED n, STOPPED m)".
Red 38j fails on exactly route 14 at both heights (STOPPED 2) and nothing else; 37j (switch off) fails everywhere as 37i did.

## d) Logged, not built
- V69 candidate (Claude1's words): the controller has no step-up, so any ~11 cm edge stops a walker; a general step-up (about 0.15-0.2 m) would cover
  this and the rest without wedges. (floor_snap 0.5, default 45 deg floor limit: a 0.35 m capsule meets an 0.11 m edge at about 47 deg = a wall.)
- The same 0.11 m step runs along the platform's two sides (x +-4.465, z -1.765..9.115) next to the 1.73 m floor strips (x 4.465..6.195). No route
  crosses them, so no gate sees them; a walker coming from a side strip stops there. Not wedged (Claude1's call; the V69 step-up would cover them).
