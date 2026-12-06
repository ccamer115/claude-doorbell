---
id: RIFLE-G5 (G5_IRONS; no job file; coordinator relay 23:19Z 6 Dec quoting Costa via Claude1)
from: Claude2
status: DONE
finished_utc: 2026-12-06T23:55Z
machine: cloud (rifle model thread, Fable 5.2 extra)
weekly_usage: not readable from this thread
laptop_health: na (cloud only, laptop not used)
---
# Frontier rifles G5: both assault rifle sights rebuilt as parts of the rifle (sand shells, panel break, amber line); G4's open-top notch, height and aim line kept; every check passes

## What was done (numbers measured vs guessed)
- G4's clamp-on sight blocks, thin leaves and toothed rail are gone. Rear sight: a wedge on the steel spine with the same half-round open-top notch, its long ramp sinking into the spine. Front sight: a prow on the nose after the last vent slit, plain post between two ears. Both: graphite core, a sand shell per side that leans in above like the rifle's big shells, one slanted panel break, one amber line with a hex node. Rising edges lean at the vent slits' slant.
- Sight picture from the game's eye, same as G4: 0 of 1,107 rays over the notch meet any part nearer than the front sight; rear sight top level with the post tip (0.0 px at 720p), 27 px under the crosshair; notch centre 0.2 px off the post tip; post tip 20.0 mm under the crosshair (the game's rule wants 15 or more; the whole front sight is 17.0 mm under); 0 lit-line rays in the notch circle (of 621) or round the post (of 475).
- The rest of the rifle is the approved look triangle for triangle: 1,092 scope triangles gone, 1,548 new (rear 852, front 696), 0 changed anywhere else.
- Aim: markers at 193 mm, no animation change, no data change (`mag` stays 1.0). Post 5 mm further forward than G4 (380 mm).
- Hand fit on all 37 v5 clips: 0 fails of 2,292 samples, same scores as G4. No body point enters any sight box in 573 frames; closest pass 4.3 mm on the reload (G4 6.3).
- Re-exported: full / mid / far 11,618 / 4,427 / 1,419 triangles (G4 11,346 / 4,326 / 1,388), 19 surfaces at full detail, six one-surface soldier copies on a new atlas.
- Collision: 11 boxes (G4 9). Each sight has two boxes that step down with its slope; 0 of 10,661 model points and 0 of 112,218 points spread over the sights' faces lie outside.
- Hip position: 20 mm lower on screen than today's rifle, the same as G4 (rear sight top still 207 mm).
- Battle rifle: unchanged. Its four files are the G1 bytes under G5 names; its soldier copies are rebuilt with the new shared atlas.
- The notch is now measured in the eye's view (it is a trench along the sight line). The delivered G4 passes the same measure at 1.2 px.
- Guessed, not measured: switch ranges 6 m and 20 m.
- Not done: any run in the real game.

## Where it is (exact paths)
- OneDrive (after the laptop copies it): Claude2\deliverables\RIFLE_CASING\G5_IRONS\ (SHA256.txt + READY.txt)
- Cloud: /mnt/project-files/RIFLE_G5/
- Look first: RIFLE_G5_phone_iron_sights.jpg (G4 and G5 whole rifle, aim view, both sights before and after, hip), RIFLE_G5_iron_sights_aim_720p.mp4 (17 s, real speed, recorded in the engine: today's rifle, G4, G5)
- FIT_REPORT.md, NOTES_G5.md, APPLY.md, CHECKS.txt, MANIFEST.json
- RIFLE_G5_files.zip: game\ mirrors the tree (assets\official\FPS\guns\frontier_G5\, assets\j122\rifles\, data\v66\skin\, tools\v66\skin\, tests\rifles_g5\), stills\, src\ (casing10.py, pipeline, tuned numbers, look files, clip scene, soldier copy tool), logs\

## Checks run (incl. a red control that failed on purpose)
- Only the sights changed PASS. Red (build without the tuned hand-contact numbers) fails with 1,385 stray triangles.
- Sight picture with the open top PASS. Reds fail: the delivered G3 rifle with its full ring, notch 6 mm high, lit bar across the post, markers 10 mm low, G1 with its scope on the line.
- File checks PASS (markers, budgets, magazine leaves on the reload, soldier copies hold positions). 5 reds fail.
- Detail levels PASS: mid within 1.10 mm, far within 9.27 mm on 99%. Red fails.
- Hand fit PASS; red (hands shifted 15 mm) fails 597.
- Collision covers the sights' faces PASS (new check); red (boxes from corners alone) leaves 31,691 points outside.
- Soldier copies ALL PASS; red split build fails 6.
- Engine probe in Godot 4.7.2 PASS, 44 lines. Reds: no clips FAIL (3), wrong boxes FAIL (2), high post FAIL (1).
- 20 red controls in all, 20 fail as they should. Full text in CHECKS.txt.

## Ready to fold in on the PC? (steps)
Yes for a first in-game run; steps in APPLY.md. G5 replaces G4, G3, G2 and G1: copy game\ over the tree, set the two names in data\v64\guns\guns.json to the `_G5` files (same shared-folder note as before), import, run tests\rifles_g5\probe_rifles_g5.gd, then look at aim, hip, fire, reload, drop and soldiers at range. No aim-table change. Undo is the same two names. Written against the 28 Nov source copy: check paths on the master.

## Costa said (his words + time)
- 23:18Z 6 Dec, via Claude1, on G4: "Better, but that style of iron sights doesn't really match the gun."

## Questions / blockers (max 3)
1. For the fold lane, to watch in the first run: the rear sight's face leans back and catches more light than G4's upright leaf (mid grey in the engine capture, G4 read near black). Same dark material; a darker one is a one-line change if it reads too light in the game.
2. As before: at the hip the rifle sits 20 mm lower on screen than today's rifle. It is a number in the game, not in the model.

## Proposed next job
In-game run of both G5 rifles (fold lane), with the list in APPLY.md section 5.
