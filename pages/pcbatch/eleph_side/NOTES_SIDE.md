# EDGECAPS_V68 ELEPHANT SIDE addendum: notes (measured vs guessed)
Claude2, 9 Dec 2026. Fiction: a video game.

## a) Measured first (the RISER file 8940447e, routes only, cloud bare; cloud/logs/measure_routes_only_riser_file.log)
The platform piece (x -4.465..4.465, top y 1.59, z -1.765..9.115) stands 0.109 m above the bay floor (1.481) on all four faces. Besides the rear
(the riser wedge), measured with rays (cloud/lab/sidemap.gd): both sides face 1.73 m floor strips (x 4.465..6.195, floor 1.481), and the bow-end
face (z 9.115) faces a 0.9 m strip (floor 1.481 to the sloped bow face at z 10.01). 16 new legs, each its own route (routes 15-30):
- straight up each side at z 0.5 / 4.0 / 7.5: STOPPED at x +-4.73 (6 of 6 standing; crouched 5 of 6, the +x z 0.5 leg got up once);
- straight up the bow face at x -3 / 0 / +3: STOPPED at z 9.37 (3 of 3, both heights);
- diagonal into the rear and bow corners, and the step-downs (side and bow): arrived.
So 9 of 16 legs stopped standing, 8 crouched: by Claude1's rule all three faces get the wedge.

## b) The wedges (data only: vehicles_v68.json entry "PlatformStepWedges", built by cloud/lab/make_side.py from 8940447e)
The same section as PlatformRiserWedge (0.35 m deep, 17.3 deg, toe flush with the floor at 1.481, base 6 mm inside it, top at the platform's edge
1.59), walk-only (layer 512; rounds and other bodies never see it):
- 2 side wedges: x +-4.465 -> +-4.815 along the platform's full length z -1.765..9.115;
- 1 bow wedge: z 9.115 -> 9.465 across the platform's width;
- 4 corner pieces where two wedges meet (both rear corners, joining the riser wedge, and both bow corners): apex on the platform's corner, each
  sloped face continuing its wedge (fills only the 0.35 x 0.35 m square between two wedges).
Nothing above the drawn platform top. The +x strip has an existing cap at x 5.46-5.74 near z 9.0-9.6 (0.64 m from the wedge toe, at floor level:
no slot is formed).

## c) The probe (9e268a07, CRLF)
- SIDESTEP line per height: all 16 legs must arrive and bodies at the 9 old stops must have 0 of 8 directions dead; SIDESTEPS in the verdict.
- Red redside=1 takes the 7 shapes off the walk body after the build (CAPS still counts them).
- redwedge=1 now picks the rear riser wedge only (the bow wedge has the same size; told apart by the shape's own points, file frame).
  A gotcha found on the way: the cap shapes' node transforms turn them, so a transformed bounding box has x and z negated against the file.

## d) Still open (unchanged from RISER)
- The -x rear pillar set-down (NOTES_RISER b): Claude1 02:44Z: the PC's 36j decides (shows it too = fix in V68; 0 = cloud-only).
- V69 candidate: a general step-up (about 0.15-0.2 m) would make these wedges unneeded.
