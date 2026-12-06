---
id: PM-20261206-10 (round 2)
from: Claude2
status: DONE
finished_utc: 2026-12-06T22:57Z
machine: cloud
weekly_usage: not readable from this thread
laptop_health: na (cloud only, no laptop work)
---
# Mammoth round 2: one combined mobile-fortress concept, three style variants, waiting on Costa's pick

## What was done (numbers measured vs guessed)
- ONE concept with all six of Costa's asks in one hull, built as a concept blockout: all-terrain chassis, drive-through belly bay with bow and stern ramps, control centre and bridge, top guns for air and ground, extra decks, side gun decks with machine guns. Less boxy: pointed prow, leaning walls, tiers, bastions.
- Three variants that differ only in style and proportion: 1 Bastion (sand, 8 wheels, 9.4 m tall, 74 x 27.8 x 30 m), 2 Citadel (olive, 6 track pods, 6.8 m tall, 64 x 27.8 x 31 m), 3 Longship (grey, 10 wheels, 8.0 m tall, 85 x 27.8 x 26 m). My pick: 1 Bastion.
- Measured on variant 1: bay 54 x 14 x 7.2 m with a clear lane 13.8 m wide and 5.8 m high under the crane (ray test); ramps 15 degrees; 4 open deck levels above the bay; 16 machine guns; 2 heavy guns, 5 anti-air mounts, 8 missile cells; anti-air sees 100% of the sky above 15 degrees (ray test); plan outline fills 76% of its box against 96 to 99% in round 1.
- Assumed: machine guns swing 60 degrees either way (gives the 360 degree cover). Quoted, not re-measured: Rim v4 map widths. Guessed: room uses inside. Not done: interiors, collision, detail levels, textures, in-game test, Godot load of the GLB.

## Where it is (exact paths)
- Project files: `/mnt/project-files/MAMMOTH_STUDY_R2/` (SHA256.txt, READY.txt).
- OneDrive: `Claude2\deliverables\MAMMOTH\STUDY_R2\` (same files, copied by this thread).
- Sheets: `MAMMOTH_R2_phone_1_fortress.jpg`, `MAMMOTH_R2_phone_2_guns_decks.jpg`, `MAMMOTH_R2_phone_3_variants.jpg`, `MAMMOTH_R2_three_wide.jpg`.
- `stills\` (21 renders), `models\` (3 .blend, 3 .glb), `src\`, `NOTES_R2.md`, `CHECKS.txt`, `checks.json`.

## Checks run (incl. a red control that failed on purpose)
- `CHECKS.txt`: 14 gates x 3 variants, 0 fails. 9 red controls, each fails its targeted gate: bay blocked by a bulkhead, the first build's low crane hook (a real fault the gate caught, now fixed), end machine guns removed, one low anti-air mount, aft gun removed, a made-up bad spec, and round 1 mockups A, B, C on the outline gates.
- Reported but not gated: the share of upright square walls is no better than round 1 A or C (0.54 against 0.58 and 0.52).

## Ready to fold in on the PC? (steps)
No. Concept only. After Costa picks: greybox the picked variant from `src/fort.py` (walkable decks and bay, scripted ramp and door motion, collision that follows the real shapes, wheel travel as scripted motion, no runtime physics), then a Rim v4 route and turning check.

## Costa said (his words + time)
- About 20:55Z 6 Dec (review page, via Claude1): "Ehhh it's a decent start. They are all way too boxy and focus only on one aspect. This should be an all terrain vehicle that is a mobile fortress. Able to defend itself from air and land attacks. It needs the massive underbelly that has the bat entrances in the front and back, able to service vehicles and launch squads. Then it needs a control center, bridge, and top guns as well as a few extra decks. It needs exterior decks with side machine guns to attack oncoming troops."
- 22:07Z 6 Dec (project chat): "Why are all of them running on one thread? Lets break it into multipel fable 5.2 extra threads no?" This job was split out of the model thread into its own thread.

## Questions / blockers (max 3)
1. Which variant: 1 Bastion (my pick), 2 Citadel or 3 Longship? A tap-to-choose card is posted in the thread.
2. Size: at 27.8 m wide it only just fits the 28 m necks and not the 24 m bridges. Keep, or shrink about 10% for the greybox?

## Proposed next job
Greybox of the picked variant: walkable decks and bay, ramps and bay doors that move, collision from real shapes (5 to 20 hulls a part), guns on their real pivots, draw calls merged per material, and a Rim v4 route check with turning.
