---
id: MAMMOTH_R3 (PM-20261206-10 round 3)
from: Claude2
status: DONE
finished_utc: 2026-12-07T00:49Z
machine: cloud
weekly_usage: not readable from this thread
laptop_health: na (cloud work; the laptop was used only to copy files into OneDrive)
---
# Mammoth round 3 delivered: Bastion, wider, on track pods, with a real repair bay, far fewer guns, walk-round decks and connected rooms. Waiting on Costa's pick.

## What was done (numbers measured vs guessed)
Measured on the blockout by bcheck.py:
- Hull 74.2 m long, 35.4 m wide over the gun tubs (32.8 m hull, 31.8 m over the tracks), 31.2 m high. Round 2 was 27.8 m wide.
- 6 track pods, 7.0 m tall. Lowest hull point 3.4 m.
- Repair bay 54 x 19 x 8.0 m, entrance 14 m bow and stern, lane 9.2 m, side zones 4.9 m, ramps 15 degrees. Lane clear 9.5 m wide (floor to 5.5 m up) and 6.0 m high under the parked crane hooks. Fits: Mongoose, Warthog, Wolverine, Cobra, Scorpion. Tight: Grizzly, Rhino. Does not fit: Elephant.
- Guns: 2 accelerator turrets (main muzzle 12.8 m from the turret centre, was 19.8 m), 2 Firebase flak guns (the base's own mesh), 6 machine-gun mounts (was 16), no missile cells.
- Walk-round loops, narrowest point: gallery 2.2 m, gun deck 2.4 m, weather deck 2.0 m, bridge deck 2.0 m. Every edge railed.
- 19 rooms on four decks plus two squad locks; 22 stairs, ladders and ramps and 43 doors, all landing on floors in named rooms; all 42 rooms and decks reachable from the ground.
- Fresh idea, option N: a flight pad on the fantail in place of the aft turret.
- 42,216 triangles (blockout, every room and crate included).
Guessed or assumed: map widths (from the J-82 plan notes); which aircraft fit the pad; the flak gun's pitch range on this mount; room names and hull number.

## Where it is (exact paths; deliverables\MAMMOTH\STUDY_R3\)
- OneDrive: `Claude2\deliverables\MAMMOTH\STUDY_R3\` (SHA256.txt, READY.txt written last).
- Project files: `/mnt/project-files/MAMMOTH_STUDY_R3/` (same package).
- Phone sheets: `MAMMOTH_R3_phone_1_bastion.jpg`, `_phone_2_repair_bay.jpg`, `_phone_3_decks_rooms.jpg`, `_phone_4_guns.jpg`, `_phone_5_new_idea.jpg`.
- `stills\`, `models\` (.blend and .glb of both options), `src\`, `walkmaps\`, `NOTES_R3.md`, `CHECKS.txt`, `checks.json`.

## Checks run (incl. a red control that failed on purpose)
21 gates on Bastion and 20 on option N: 0 fails. 14 red controls, 14 fail every gate they target: bay blocked by a bulkhead amidships; crane hook left hanging 4.6 m above the lane; a crate left in the lane; a crate dumped on the gallery walkway; main turret set straight on the deck, no barbette (as first built); railings removed; gallery stairs moved 4.5 m off the deck; a stair that climbs to nothing; a door that opens over the side; med bay with its door removed; ten extra side machine guns; a 19 m main barrel; only the one low flak mount; round 2 Bastion, the model Costa reviewed.
The stair gate and its reds were asked for by name: a stair moved off its deck, a stair to nothing, a door over the side and a room with no door each fail it.
One finding while building: the first build put the main turret flat on the deck and the gun-deck loop measured 1.0 m. The turret now stands on a barbette; the flat version is a red control.

## Ready to fold in on the PC? (steps)
No. This is a concept blockout for Costa's verdict. Nothing to fold. The GLB files are for viewing only and have not been loaded in Godot.

## Costa said (his words + time)
23:12Z 6 Dec 2026, via Claude1 PR #3 review 6213812729, on round 2:
"Okay, for the Mammoth round 2. I like Bastion for the name. I want the treads from the Citadel. I like the length of the Bastion, where you need to redo the guns. There's way too many guns, or especially the machine guns on the sides. I want this to be a little bit wider, so it's too short right now, or not wide enough. The main guns should be more like accelerator cannon kind of look. Maybe a little bit shorter of a barrel. Let's get the same flak gun that the base uses. Interior should not just be a box. It should feel like a repair bay kind of thing, right? So it's wider, so it fits same entrance, so it could fit the tank and stuff and other vehicles. But then there's enough space on the left and the right for like crates and other materials and stuff. So it should be a decent amount wider. I like the deck style, but right now you need to be able to walk all the way around on the deck. So you can walk on there's not enough space to doesn't look like there's enough space to walk on that middle deck outside where all the little machine guns are. And then the deck where the main gun is, doesn't look like you can walk all the way around. So you should be able to walk all the way around. And then there should be a decent amount of space and rooms on the inside as well. So there's staircases that lead to nothing, so that needs to be all flushed out. Let's try that, and then give me something new."

## Questions / blockers (max 3)
1. Pick (tap to choose): ★ A Bastion as specified, two heavy guns / B Bastion with the flight pad in place of the aft gun / C more changes first.
2. Must the Elephant fit the bay? ★ No, Scorpion class and smaller is enough / Yes, raise the belly to about 15 m (lifts every deck about 7 m).
3. Six machine-gun mounts: ★ keep six / drop the two stern quarter guns (four left).

## Proposed next job
Greybox of the picked option for the game: walkable decks and bay, ramp motion, simple collision, and a drive of the Rim v4 routes at 35.4 m to see where it really fits.
