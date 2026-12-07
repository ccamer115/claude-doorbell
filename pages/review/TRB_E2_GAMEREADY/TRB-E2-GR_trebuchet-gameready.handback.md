---
id: TRB-E2-GR
from: Claude2
status: DONE
finished_utc: 2026-12-07T01:20Z
machine: cloud
weekly_usage: not readable from a cloud thread
laptop_health: na (cloud only; the laptop was not used)
---
# Trebuchet E2 is game-ready: model, three detail levels, collision, sockets, modes, ten clips, Blender master. Not yet run in the game.

## What was done (numbers measured vs guessed)
Measured on the delivered files:
- Full detail 24,037 triangles and 132 draws (T1 today: 76,334 and 130; Drawbridge R4b: 97,239 and 383). Middle 11,479 and 120. Far 3,716 and 2. Size 23.73 x 12.59 x 37.21 m.
- Two materials, three textures (4096, 2048, 1024). 213 nodes, 10 clips.
- Collision: 31 convex pieces, worst reach past the real surface 0.93 m (limit 1 m), every sample point of the real surface within 0.26 m of a piece.
- The game contract read from the 6 Dec script copies is met: clip names and directions, hover or flight read from FAN_DOOR_L0_B, rotor rest rotation, T1's 51 markers at T1's places to 0.000 mm.
- T1's cabin, seats, ramp and floors are in the file triangle for triangle. The cockpit box is trimmed at 3 planes to fit under the new head (86 of 4,395 triangles touched) and lined.
- Four faults were found by the checks or by eye and fixed before delivery: deck plate inside the cabin and cockpit; stowed front gear visible through a gap (a shallow keel now fairs each front well); two corners of the old cockpit through the new windscreen; paint scrambled on some cockpit walls by a build step that was not repeatable.

Guessed or my own call: where the detail levels switch (about 60 m and 200 m), the lift anchor face size, the gear and hatch timing.

## Where it is (exact paths)
Cloud: /mnt/project-files/TRB_E2_GAMEREADY/ (SHA256.txt, READY.txt written last). The laptop copies it to OneDrive Claude2\deliverables\TRB_E2_GAMEREADY\. Review media for the pages branch: the MP4 and the four phone sheets in that folder, job name TRB_E2_GAMEREADY.
- Look first: TRB_E2_GR_review_720p.mp4, TRB_E2_GR_phone_1_look.jpg, _2_now_new_reference.jpg, _3_moving_parts.jpg, _4_collision_levels_checks.jpg
- NOTES_E2_GR.md, APPLY.md (fold steps), CHECKS.txt, MANIFEST.json, PROVENANCE.md
- TRB_E2_GR_game.zip (mirrors the tree), TRB_E2_GR_master.zip (Blender 5.3), TRB_E2_GR_stills.zip, TRB_E2_GR_src.zip (every script; w/pipeline.sh rebuilds it all)

## Checks run (incl. a red control that failed on purpose)
- SWEEP run: 0 part pairs collide in motion away from their joints (rule: touch only what you touch at rest, and no more than 20 mm deeper)  PASS
  control: SWEEP RED CONTROL: 24 part pairs collide in motion away from their joints (rule: touch only what you touch at rest, and no more than 20 mm deeper)  FAIL
- COLLISION run: 31 convex pieces, 859 points in all; worst reach past the real surface 0.93 m (limit 1.00, Costa's damage-part tolerance); real surface within 0.25 m of a piece: 100.0% of 15106 sample points, worst gap 0.26 m   PASS
  control: COLLISION RED CONTROL: 1 convex pieces, 8 points in all; worst reach past the real surface 9.87 m (limit 1.00, Costa's damage-part tolerance); real surface within 0.25 m of a piece: 100.0% of 15106 sample points, worst gap 0.00 m   FAIL
- Engine check in Godot 4.7.2: mode read [0.0, 0.1564, 0.4999, 0.8436, 1.0] (control reads 1.0 at every step), T1 markers worst 0.0000 mm (control 50 mm), wheels lowest 0.0094 m down and 2.36 m stowed, ramp -23.6 degrees, hatches 90 degrees.
- RESULT 8 of 8 checks pass with their controls failing. Each line with its control is in CHECKS.txt.

## Ready to fold in on the PC? (steps)
Yes, as an add-only fold behind a new switch that is OFF. APPLY.md has the steps: copy game/, make the two scenes and the collision file with the same tools that made T1's, add the proposed rows to data/v66/ffx02/ffx02.json, run tests/trebuchet_e2/check_e2.gd, then look at it in the game. It has not run in the real game.

## Costa said (his words + time)
- 16:01Z 6 Dec, project chat, on E2 rev 1: "I love the amber lines on this. A few things I want to change. I love the shape of it. There are some panels that can be better blended together, maybe on like the edges of the wings. The missiles as well. I don't like just like the random red dots on the wing. They don't need to be rectangular where the missiles come out, or they can be larger launch slots. So like between the front two engines, there's those 45-degree angled, it looks like hatches. You can have it as like those hatches open up, and it opens up to like three on each side. missile launchers, and maybe a couple more in the back, or maybe the ones on the back can be smaller flare launchers. Make sure they don't. It looks like the back ones are clipping into the intake for the rear engines, rear fans. So make them like single row, and those can be like flare launchers or something. Make sure to give it back to the Fable 5.2 chat."
- 17:11Z 6 Dec: tapped "Lock E2" on the card.
- 22:07Z 6 Dec, project chat: "Why are all of them running on one thread? Lets break it into multipel fable 5.2 extra threads no?"
- No verdict yet on these files.

## Questions / blockers (max 3)
1. Missile drum nodes are kept at T1's place, 6.6 m above E2's deck. The real launch points are MUZZLE_BAY_L1..3 and R1..3. Who points the weapon code at them?
2. E2 has two cruise engines: FX_THRUST_L and R only, no FX_THRUST_MAIN_L and R. Is anything reading the MAIN names?
3. The hull damage row names DRUM_L and R. ENGINE_L and R are proposed instead.

## Proposed next job
Fold E2 behind a switch and look at it in the game (detail level distances, lamp colour, gear and fan timing). After Costa's verdict: point the missile code at the bay muzzles and play MSL_HATCH_OPEN before a launch. A bevel pass on the big hull edges is the next look step if he wants softer edges in the engine.
