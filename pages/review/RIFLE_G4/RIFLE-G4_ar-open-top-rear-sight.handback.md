---
id: RIFLE-G4 (G4_IRONS; no job file; coordinator relay 23:04Z 6 Dec quoting Costa via Claude1)
from: Claude2
status: DONE
finished_utc: 2026-12-06T23:15Z
machine: cloud (rifle model thread, Fable 5.2 extra)
weekly_usage: not readable from this thread
laptop_health: na (cloud only, laptop not used)
---
# Frontier rifles G4: the assault rifle's rear sight is now open at the top and sits only under the crosshair; every check passes

## What was done (numbers measured vs guessed)
- The rear sight's full ring is gone. The rear leaf ends at the height of the ring's centre with a half-round notch cut down from its top: the lower half of the ring only. Front post and guards, the low matched pair, the rail, colours and aim line are G3's.
- Open top, measured from the game's eye: 0 of 1,107 rays over the notch meet any part of the rifle nearer than the front sight; 0 of 112 notch-edge vertices above the notch centre; the rear sight's top is level with the post tip (0.0 px at 720p) and 27 px under the crosshair.
- Notch centre 0.0 px off the post tip; post tip 20.0 mm under the crosshair (the game's rule wants 15 or more; the whole front sight is 17.2 mm under); 0 lit-line rays in the notch circle (of 621) or round the post (of 475).
- The rest of the rifle is the approved look triangle for triangle: 1,092 scope triangles gone, 1,276 new, 0 changed anywhere else.
- Aim: markers at 193 mm, no animation change, no data change (`mag` stays 1.0).
- Hand fit on all 37 v5 clips: 0 fails of 2,292 samples, same scores as G3. No body point enters either sight in 573 frames; the left hand passes the rear sight 6.3 mm clear on the reload.
- Re-exported: full / mid / far 11,346 / 4,326 / 1,388 triangles (G3 11,386 / 4,342 / 1,392), 19 surfaces at full detail, 9 collision boxes with 0 points outside, six one-surface soldier copies on a new atlas.
- The rear sight is 14 mm lower than G3's, so at the hip the rifle sits 20 mm lower on screen than today's rifle (G3 34 mm).
- Battle rifle: unchanged. Its four files are the G1 bytes under G4 names; its soldier copies are rebuilt with the new shared atlas.
- Guessed, not measured: switch ranges 6 m and 20 m.
- Not done: any run in the real game.

## Where it is (exact paths)
- OneDrive (after the laptop copies it): Claude2\deliverables\RIFLE_CASING\G4_IRONS\ (SHA256.txt + READY.txt)
- Cloud: /mnt/project-files/RIFLE_G4/
- Look first: RIFLE_G4_phone_iron_sights.jpg (aim view, G3 against G4, rear sight before and after, side, hip), RIFLE_G4_iron_sights_aim_720p.mp4 (17 s, real speed, recorded in the engine: today's rifle, G3, G4)
- FIT_REPORT.md, NOTES_G4.md, APPLY.md, CHECKS.txt, MANIFEST.json
- RIFLE_G4_files.zip: game\ mirrors the tree (assets\official\FPS\guns\frontier_G4\, assets\j122\rifles\, data\v66\skin\, tools\v66\skin\, tests\rifles_g4\), stills\, src\ (casing9.py, pipeline, tuned numbers, look files, clip scene, soldier copy tool), logs\

## Checks run (incl. a red control that failed on purpose)
- Only the sights changed PASS. Red (build without the tuned hand-contact numbers) fails with 1,385 stray triangles.
- Sight picture with the open top PASS. Reds fail: the delivered G3 rifle with its full ring (93 edge vertices above the centre, 105 rays blocked), notch 6 mm high, lit bar across the post, markers 10 mm low, G1 with its scope on the line.
- File checks PASS (markers, budgets, magazine leaves on the reload, soldier copies hold positions). 5 reds fail.
- Detail levels PASS: mid within 1.16 mm, far within 9.14 mm on 99%. Red fails.
- Hand fit PASS; red (hands shifted 15 mm) fails 597.
- Soldier copies ALL PASS; red split build fails 6.
- Engine probe in Godot 4.7.2 PASS, 44 lines. Reds: no clips FAIL (3), wrong boxes FAIL (2), high post FAIL (1).
- 19 red controls in all, 19 fail as they should. Full text in CHECKS.txt.

## Ready to fold in on the PC? (steps)
Yes for a first in-game run; steps in APPLY.md. G4 replaces G3, G2 and G1: copy game\ over the tree, set the two names in data\v64\guns\guns.json to the `_G4` files (same shared-folder note as before), import, run tests\rifles_g4\probe_rifles_g4.gd, then look at aim, hip, fire, reload, drop and soldiers at range. No aim-table change. Undo is the same two names. Written against the 28 Nov source copy: check paths on the master.

## Costa said (his words + time)
- About 23:00Z 6 Dec, via Claude1, on G3: "No I don't like the circular ring that covers the whole reticle, only the one that covers the bottom."

## Questions / blockers (max 3)
1. For the fold lane, to watch in the first run: at the hip the rifle sits 20 mm lower on screen than today's rifle (the game hangs it from its highest point, now the rear sight's top). Say if it should come up; it is a number in the game, not in the model.

## Proposed next job
In-game run of both G4 rifles (fold lane), with the list in APPLY.md section 5.
