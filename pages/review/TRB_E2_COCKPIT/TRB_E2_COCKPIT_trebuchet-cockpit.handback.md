---
id: TRB_E2_COCKPIT
from: Claude2
status: DONE
finished_utc: 2026-12-07T05:10Z
machine: cloud
weekly_usage: not readable from a cloud thread
laptop_health: na (cloud only; the laptop was not used)
---
# Trebuchet E2 has a real cockpit with see-through glass; the cockpit camera looks out over the panel. Launch markers, the anchor table and the old thrust names as nodes are in. Not yet run in the game.

## What was done (numbers measured vs guessed)
Measured on the delivered files:
- From the game's cockpit camera point (model 0, 6.35, 14.30; 85 degrees) 54.7% of the frame looks out through glass to open air, the centre of the frame included (revision 2: 0%, a wall 0.10 m ahead). On an engine still with a key colour behind the craft: 54.7% (revision 2: 0.0%). The glass lets 91% of the light through from inside.
- Full detail 25,695 triangles in 135 draws (revision 2: 24,037 in 132). The fine cockpit detail is 1548 triangles in 2 draws on one node, COCKPIT_DETAIL, tagged to hide past 30 m. Middle 11,545, far 3,794: no room in them.
- Outside against revision 2: sight lines at the craft from all round (70 m out), first surface met in the new file against revision 2, more than 1 mm apart: full detail 0 of 16165 anywhere but the windscreen (hover pose 0 of 15962, middle 0 of 16315, far 0 of 16312). At the windscreen, by design: 7 lines meet glass up to 5.1 mm from where it was in any of the four comparisons (the two panes are 30 mm wider, to the centre line, which moves their fold a little), 3 lines meet the sill or skin where the centre bar stood, 2 grazing lines that slip under the edge of a pane now meet the window's frame or the inside pane where they met the skin under the pane (up to 65 mm apart; hover pose 3, middle 0, far 0). 0.5% of all lines meet a canopy pane first: there you now see into the room through the same tint.
- Six LAUNCH_BAY markers, 12 m up each bay's launch line. 384 launches (6 bays x 64 aims: every 30 degrees from dead ahead round the bay's own side to dead astern at 80, 60, 40 and 20 degrees down, level, 25 and 60 up, and across the hull at level, 15 and 45 up), flown muzzle > LAUNCH_BAY marker > 300 m along the aim as a 0.2 m wide path, hatches open, in flight, hover and gear-up poses: 0 meet the craft's mesh or its 31 collision pieces. Markers are 12.00 m up the launch line, 0.0013 mm off it. Each muzzle sits inside its side's belt collision piece: the path is out of it after 0.14 m (the game must not count the craft's own hull over that first stretch).
- Six anchors and the two old thrust names, hover and flight, in all four model files: worst 0.0121 mm between the node in the file, the table in the sockets file and the marker in the collision data (gate 300 mm). The two old names are nodes at the same nozzles and are not in the anchors list (6 anchors), so no second glow.
- Sweep of every moving part: 0 collisions. Collision: 31 pieces, worst reach 0.93 m. Walk pieces 71 (cockpit ones follow the new room).

Guessed or my own call: the camera point is from the 28 Nov source copy; the room's fittings are my design on T1's seat layout; the windscreen's centre bar came off because it stood on the centre of the view (Costa is told on the phone sheet and can have it back); the screens' brightness has not been seen in the game's light.

## Where it is (exact paths)
Cloud: /mnt/project-files/TRB_E2_COCKPIT/ (SHA256.txt, READY.txt written last). The laptop copies it to OneDrive Claude2\deliverables\TRB_E2_COCKPIT\. Review media for the pages branch: the clip and the three phone sheets, job name TRB_E2_COCKPIT.
- Look first: TRB_E2_COCKPIT_view_720p.mp4 (20 s: the cockpit camera looking round, the same camera before, the canopy from outside), TRB_E2_COCKPIT_phone_1_cockpit_view.jpg, _phone_2_outside_before_after.jpg, _phone_3_stations_levels_checks.jpg
- NOTES_E2_COCKPIT.md, APPLY.md (the whole fold, cockpit steps marked NEW), CHECKS.txt, DELTA_2_cockpit.md (against revision 2), MANIFEST.json, PROVENANCE.md
- TRB_E2_COCKPIT_game.zip (complete, mirrors the tree, same paths as revision 2), TRB_E2_COCKPIT_master.zip (Blender 5.3), TRB_E2_COCKPIT_stills.zip, TRB_E2_COCKPIT_src.zip (every script)

## Checks run (incl. a red control that failed on purpose)
- K cockpit view PASS. Control: revision 2 file, same point: 0.0% looks out, nearest wall 0.10 m ahead of the camera. New file with every pane drawn on both faces at the old tint: 14% of the light gets through. The second build of this job (one window frame wall faced into the pillar): 23 lines meet a back.
- L launch paths PASS. Control: the same aims flown straight from the muzzle: 300 of 384 meet the craft. With the marker 3 m up the line: 155 of 384.
- M glow anchors PASS. Control: the same files against T1's collision markers (what the laptop's generated data had inherited): FX_LIFT_L0 2.64 m, FX_LIFT_L1 0.54 m, FX_LIFT_R0 2.64 m, FX_LIFT_R1 0.54 m, FX_THRUST_L 4.39 m, FX_THRUST_R 4.39 m, FX_THRUST_MAIN_L 0.79 m, FX_THRUST_MAIN_R 0.79 m.
- N outside unchanged PASS. Control: the first build of this job (the skin round the windows on one side split the mirrored way): 40 of 16165 lines differ anywhere else (up to 160 mm) and 14 at window edges.
- O detail levels PASS. Control: revision 2 has no COCKPIT_DETAIL mesh.
- SWEEP run: 0 part pairs collide in motion away from their joints (rule: touch only what you touch at rest, and no more than 20 mm deeper)  PASS
  control: SWEEP RED CONTROL: 24 part pairs collide in motion away from their joints (rule: touch only what you touch at rest, and no more than 20 mm deeper)  FAIL
- COLLISION run: 31 convex pieces, 859 points in all; worst reach past the real surface 0.93 m (limit 1.00, Costa's damage-part tolerance); real surface within 0.25 m of a piece: 100.0% of 15125 sample points, worst gap 0.28 m   PASS
  control: COLLISION RED CONTROL: 1 convex pieces, 8 points in all; worst reach past the real surface 9.87 m (limit 1.00, Costa's damage-part tolerance); real surface within 0.25 m of a piece: 100.0% of 15125 sample points, worst gap 0.00 m   FAIL
- Engine check in Godot 4.7.2: binding PASS. New lines:
  - pit detail node COCKPIT_DETAIL: 1 mesh, 1548 triangles in the full-detail file, hidden past 30 m (visibility_range_end set and read back on 1); middle and far files carry 0 and 0  PASS
  - pit_red detail: the same look-up in the middle-detail file finds 0 meshes to hide  fails as it should
  - pit glass: 2 surfaces with the inside-face material and 1 with the outside-face material, as imported: blended, back face culled, inside alpha at most 0.15, outside at least 0.5; wrong []  PASS
  - pit_red glass: the same rule on the 131 painted surfaces passes 0  fails as it should
  - pit launch markers: 6 of 6 found, worst 0.0029 mm from the point 12.00 m up their muzzle's launch line  PASS
  - pit_red launch markers: the muzzles themselves are 12000 mm or more from those points  fails as it should
  - pit anchors: 16 readings (six anchors and the two old thrust names, hover and flight): worst 0.0122 mm from the sockets file's table (gate 300 mm)  PASS
  - pit_red anchors: T1's own nodes of those names are up to 4.39 m from the table (16 found)  fails as it should
- RESULT 9 of 9 checks pass with their controls failing. Each line with its control is in CHECKS.txt. The room is closed (check I): 0 of 1515 T1 triangles from the cockpit forward (trimmed pieces included) and 0 of 1546 triangles of the new cockpit detail have a point that can see the sky past the skin and the glass (25 points a triangle, 80 directions, both faces). From the camera point, the seats and the door, 0 of 3600 sight lines leave the room without meeting a wall or a pane.

## Ready to fold in on the PC? (steps)
Yes, behind the switch that is OFF. APPLY.md is the whole fold. New against revision 2: keep four materials (two canopy glass faces with culling on), keep COCKPIT_DETAIL out of the static merge and hide it past 30 m, take the cockpit's walk pieces and the markers from this package's collision JSON, keep the craft drawn in the cockpit view, and fly missiles muzzle, LAUNCH_BAY marker, aim from the bays on the target's side.

## Costa said (his words + time)
- 02:57Z 7 Dec, review page, through Claude1 and the coordinator: "Almost, add a proper cockpit so when it's the cockpit view you can see through the window. Don't change the outside too much if you don't have to." and "its great so far just that small tweak."
- No verdict yet on these files.

## Questions / blockers (max 3)
1. For Costa: the windscreen's centre bar is off so the middle of the cockpit view is clear glass. Keep it off, or put it back and accept a thin post in the middle of the view?
2. For Claude1: the 28 Nov copy of aim_v58.gd hides the craft in the cockpit view. It has to stay drawn for the cockpit to show. Is that still so in the master?
3. For Claude1: is the master's cockpit camera point still seat + [0, 0.45, 0.40 toward the nose]? The view over the nose is 6.8 degrees below level from there; raising the point by 0.15 to 0.30 m gives more (numbers in NOTES section 3).

## Proposed next job
Laptop smoke of these files: cockpit view with the craft drawn, glow gates in hover and flight, 20 launches through the markers. Then Costa's look at the cockpit in the game. Badger R8 (cannon detail) is next in this lane on Tuesday 8 Dec.
