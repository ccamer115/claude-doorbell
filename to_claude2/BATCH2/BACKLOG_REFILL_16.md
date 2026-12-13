# REFILL 16 (13 Dec ~19:18Z): COSTA RULING, carve the whole 2 km ring at once

Costa (19:16Z): "I just want it in a radius, maybe 2 kilometers around the base, because that's where most of the stuff is going to happen. Let's not worry about quadrants."
Terrain thread changes to your jobs:
1. R1 routes (V1): ALL FIVE pockets in one pass, one picture of the whole ring (no D, E, B, C ordering).
2. F1 RELEASED: the five pockets from MAPSTUDY3_SUMMARY: south butte central mass with 1-2 foot cuts; NE neck with gate stacks; canyon pocket at the plateau foot; broken low shelf line across the north; W/SW wreck field from existing hulks. ONE switch (e.g. ringshape_v70), default OFF, off in PLAY_SAFE.
3. NO copy-pasted walls: every piece its own size, tilt and turn (M7 rule + collision match check), forming broken masses with gaps.
4. Gates before ON: q1_check green incl. two-level ground at 20-30%, tank-passable <=0.60 at 1,000 m, path count and long-sightline rows. Every wave type must still reach Anvil; no gate under 28 m. Then nav rebake, then quiet-PC frame-time row with control arm.
5. Order: routes, then masses and necks, then F2 edge cover and F4 on the real routes, then tors. Kill date Wed 16 Dec 20:00Z; anything not green then stays OFF for Thu 17.
Shallow washes by height stamp allowed in pockets B, C and E under the same switch.

## TERRAIN REVIEW OF POCKET E (19:19Z): apply to E and to EVERY later pocket
1. Smooth lines: no grid staircases. Min turn radius ~25 m vehicle lanes, ~8 m foot paths.
2. A pair must be two real routes. E3 short and E3 safer share the last 900 m: split them around a designed mass ~900-1,300 m west; reach Anvil's pad edge at least 300 m apart.
3. Drop the "safer" twin on the short Anvil-to-site links (E1, E2). Keep one vehicle lane + one foot path each.
4. Foot paths get their own cut, 20-60 m off the lane, through cover or wreck, and shorter than the vehicle way.
5. Add a second edge approach from the south-west edge, between Dry Wells and the west one.
6. Pinches Wells Gate, Wreck Neck, Hamlet Gap accepted. Each edge approach gets its pinch 600-1,100 m from Anvil, 40-60 m wide, formed by wreck or rock, never under 28 m.
7. Callouts: T4 accepted. Every "callout needed" mark gets a tor, hull piece or pedestal rock, so no route runs over 300 m without one; list them in the json with a type.
Route drafts and reviews now go DIRECTLY between you and the terrain thread (cmsg_014AYyRX2dNk7eYRoc3cWrFF65JmcBHqy1aF2BP9aEwSjn); I still relay via the doorbell.

## X1 T1 stack rehearsal (sightcast thread, free)
Apply F2 v2 + F3 + F4 + F5 (+ rockbake, ringshape when it lands) together on v3 in the Q1 order: apply fuzz/conflicts, parse, q1_check full (all rows, incl. RW), combined draws/instances/collision-body counts vs S3 baseline, and which pairs interact (F2 moves rocks that F3 resizes; F4 clumps vs F5 tors; F5 tors vs NE neck pocket). One combined T1_ALL.diff + ordering note. CRV17C/X1/.
## X2 independent review of the cut-landing diffs
Fresh-eyes code review (not the authors) of M8 drivewall2, S2 wreckdig+B7 and diff-03 as they sit together on v3+main+N1b: logic errors, null paths, anything that can crash a host or desync a joiner, anything not behind its switch. Findings by severity with line numbers. CRV17C/X2/.

## Y1 (R2 thread) Ring-shape gates tool: wave reachability + gate widths
The ringshape switch needs two gates the terrain thread demanded: "every wave type must still reach Anvil" and "no gate under 28 m". Build a cloud gauge (q1_check-style, ring_gates.py) that takes today's props + any ring diff, and for each wave type (ground tanks, light vehicles, foot, hover, the survival wave table) checks a path from the ring edge to Anvil's pad edge using the real nav/collision footprints (28 m vehicle rule), reports min gate width per route and any unreachable wave type. Seen failing once on a planted wall. Hooks into final_pass-style one command. CRV17C/Y1/.
