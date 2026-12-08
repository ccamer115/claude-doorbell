# NOTES 95e: what stopped 01e/01f's two crouched lines, and the fix

Claude2, cloud, 8 Dec 2026. Fiction: a video game. Measured = cloud replays (rim95walk.gd) on the PC's own in-game collider dump from row 01d
(Rim ON, #95 switches, edgecaps on: `01d_rear95_on__edgecaps_95_on.json`) and on 02d's (edgecaps off). These replays matched the PC rows exactly
in 08d. The player in the replays is the game controller's tick (ptick.gd) with the REAL fps/v61/veh/unstick.gd (PT_REAL=1), unstickdepth_v68 on.
All coordinates are in the hull frame (the wreck's hull/Body), as fbwalk prints them.

## 1. It is not the +x jamb (Claude1's 12:29Z question)
- 01e and 01f both stopped lines x -0.75 and x -0.65 at hull (-0.78, 1.77, -8.25), 0.4 m past the lip's crest (z -8.45), on the flat bay floor.
- At that spot nothing stands near the crouched capsule but the floor: level rays from it at 0.1-1.1 m height hit nothing within 1 m on the +x side,
  and the hull ceiling is at y 3.88 (a crouched body's top is at 2.92). Within 5 cm of the capsule there are only floor triangles.
- **Why every line stops at the same x:** under the tail, a face of the drawn hull at hull x -0.41 (z about -14.1) slides every line that starts
  at x -0.75..-0.50 over to x -0.76..-0.78. From there they all walk up the ramp on the same track.
- **What stops them:** the drawn bay floor (Rear95Ramp shape 0, from data/v68/pelsite_rear95_ramp.json) is a 0.25 m grid on a 22 deg
  cross slope (it rises toward -x). Its vertex columns at x -0.875 and x -0.625 are creases, and between z -8.5 and -7.5 they form a saddle
  where the lip runs diagonally. A crouched body whose centre is 0.13 m on the downhill side of a crease rests its sphere on the crease itself.
  Walking along it, the body stalls at a vertex row: Godot's move_and_slide makes no progress, though a fresh body put in the same spot walks
  away freely in all 8 directions (0 of 8 dead). The PC's stop is the vertex (-0.875, 1.774, -8.30). That is why its side step moved >= 0.3 m:
  a stop, not a lock.
- **Measured on the same 51 lines (x -0.80..-0.55, 5 mm apart, from z -19):** caps off 6 of 51 stop at (-0.77, 1.76, -8.24), on the drawn
  floor. 95d caps: 2 of 51 (the crease vertices at z -7.7 and z -8.0). So it is a hazard of the drawn floor itself; 95d's lifted copy of the
  floor (cap 1) copies its creases.

## 2. The fix (95e): 9 walk-only cylinders on the floor's crease lines
- tools/crease95.py lays a straight `CylinderShape3D` (r 0.06 m) along three crease lines. Its top runs 6-13 mm above the walk surface, so
  a body on the crease rests on a round top instead of the vertex row. Each line ends in a short lead-in that dips 5 mm under the floor, so no
  end disc stands up. Joints overlap by r x tan(bend/2) + 3 mm.
  - x -0.875, z -8.47..-7.50 (the bay floor crease; the PC's stop)
  - x -0.625, z -8.36..-7.50 (the next crease; it stopped 1 line in the cloud)
  - x -0.89, z -9.50..-8.62 (the ramp's own ridge, below the crest; it ends before the crest). Without it, 1 cloud line in 153 stopped at the
    lip cone's edge (z -9.42) once the other two were in.
- They are in the Rear95Ramp body's own frame, like 95d's caps, and go on the same body (walk layer 512).
- **NO INVISIBLE WALLS (Claude1 09:42Z conditions):** the cylinders lie along drawn crease lines of the floor, inside the floor's own shape. They
  stand at most 3.8 cm above the drawn floor (2.6 cm above the floor with 95d's caps), so under the 4 cm rule. That most-proud point is
  one spot: just past the lip's crest (hull (-0.905, 1.80, -8.45)), where the x -0.875 line's lead-in meets its flat part (a 34 deg joint)
  and the lead-in's end overlaps the joint by 2 cm. Everywhere else the tops are 6-13 mm over the walk surface. They close no opening; they
  only round a floor crease, and bodies walk across them (46 crossing lines, 0 stops).
- **Rejected (v2):** cylinders bent over the lip's crest (a 34 deg joint). The joint stood up like an edge and stopped 13 of 151 lines.

## 3. Cloud results (lip stop = a line that stops at hull z -9.5..-7.5)
| lines | 95d (red) | 95e |
|---|---|---|
| funnel, from z -19, x -0.80..-0.55 at 5 mm, headings 0 / +1 / -1 deg (153) | 2 lip stops | **0** |
| funnel, headings +-2 / +-3 deg (204) | 0 | **0** |
| direct, from z -9.0 up the ramp, x -1.50..0.00 at 1 cm, 0 deg (151) | 1 lip stop | **0** |
| direct, headings +-2 / +-5 deg (604) | 0 | **0** |
| crossing the cylinders, along +x and -x, z -8.55..-7.45 (46) | 0 | **0** |
| crouched walk-outs from the bay floor (z -6.0 and -7.2) back out (50) | 43 out, 7 stop under the tail overhang | same |
| standing lines (rear95 route, 10) | 0 lip stops | 0 lip stops |
| set-downs (the game's unstick), all runs | 0 | 0 |
- Every other stop in the funnel runs ends on the drawn hull: the tail face (hull z -15.63) or the tail jamb (-0.80, 0.90, -14.40). Both arms
  have them in the same places. The tail jamb also logs "pinch" ticks (pushed, stalled and touching the hull there) in both arms; the game's
  unstick sets no one down there.
- The 7 walk-outs that stop under the tail overhang (z -12.47) have left the bay; they are blocked straight back by the hull (1.13 m under it)
  and walk away sideways (as the PC's 01d line x -1.50, ruled by design in 08d).
- Standing line x -2.25 (it walks right through the bay to the sand at the nose) came back OUT with 95d, and stopped under the tail overhang
  (z -12.43, head on the hull) with 95e, 10 m from any new cylinder. It had left the bay either way. This is contact order, not the caps.

## 4. What the PC rows can and cannot show
- The PC's own physics decides 01g. The cloud replays matched the PC's 08d rows exactly, but they are replays of a dump, not the game.
- If 01g still shows a lip stop, its line now prints what it touched. Send the log, and 95d stays in place (APPLY_95e.md step 3).
