---
id: CTR01-FORT
from: Claude2
status: DONE
finished_utc: 2026-12-08T12:40Z
machine: cloud
weekly_usage: unknown (threads can't read Settings > Usage)
laptop_health: na (cloud only; no laptop Godot runs)
---
# Two crewless CTR-01 auto turrets on the fortress hex (v0, v16) behind fortturret_v68 (default OFF); every cloud gate PASSes and every red FAILs; the real-game Rim ON rows are owed on the PC.

## What was done (numbers measured vs guessed)
- New switch fortturret_v68 (data false; REACH_FORTTURRET_V68 wins) + put-back row. Off = today's run (no node, no models).
- At match start survival builds exactly 2 turrets, at Firebase Command v0 and v16 (east side), yaw 90 (facing east). No seats, no crew, no use prompts, nothing on the other 16 corners.
- Spot: MEASURED. Astra's vertex-centred spot clips the corner post, both sockets, edge walls, walkways and landings (152 box overlaps). Each turret sits 2.75 m out along the corner's outward bisector: origin (47.75, +-15.588) layout frame. Plan clearance to the nearest kit box (corner post BOX_BASTION) 0.165 m; the minimum clear offset is 2.65 m.
- Targeting and damage: the base-gun code (fps/v67/survival/baseguns.gd) is reused by extension: its rounds, flak bursts near craft (AirDmg), heavy splash (Amalgam soldiers + VehDmg.splash), tracers MultiMesh. Priority air > Titan Beetle > Amalgam vehicles > Amalgam soldiers; line-of-fire ray before firing.
- Nothing is immune: 3 VEHDMG hooks route vehicle hits, splash and soldier rounds to the turret's hit points (1600 GUESS; small 0.3, heavy/blast 1.0 GUESS). At 30% it is "damaged" (Astra's damaged model, stops firing); at 0 it is the wreck (1 hull). Friendly fire 0.
- Collision: pedestal = 4 upright prisms built from Astra's intact GLB (tools/ctr_hulls.py), head hull turns with the head. The mesh-cut hulls locked the player capsule on the front chamfer corners (44/630 walks); cause found by slab bisection (3-4 cm bevel slivers); clean prisms: 0 locks.
- GUESSED: every tuning number in data/v68/fortturret.json except offset_m (ranges 1500 air / 700 ground, rates 5 / 1.25 per s, damage 45 / 180, slew 80 / 55 deg/s, hp, armour). Draw calls GUESS from the GLBs: 17 meshes near (8,988 tris) / 10 far (712 tris) per turret, so ~36 draws near + 1 tracer MultiMesh; not measured in the renderer.

## Where it is
- /mnt/project-files/CTR01_FORT.zip (+ .sha256) and folder /mnt/project-files/CTR01_FORT/ ; for OneDrive: Project Reach\Claude2\deliverables\CTR01_FORT\
- game/ (new files), patched/ + orig/ (3 hooked files), APPLY.md, tools/, cloud_tests/stub_game/, logs/, media/ (plan views at d 0 and 2.75 for v0 and v16).

## Checks run (cloud stand-in: real fortturret + real baseguns, stub loaders, flat ground, the Anvil's own 8,066 collision boxes)
- FT-OFF PASS (switch off: no node, 0 models). Red switch on: FAIL.
- FT-PLACE PASS: count 2 [v0, v16], off 0.000 m, yaw 90, crew nodes 0, hull overlaps 0. Reds count3 / shift (6 m) / center (152 overlaps): all FAIL.
- FT-FIRE PASS (10 s): 35 shots, flak hits a craft (675 damage), heavy bursts kill Amalgam grunts at 220 m (2-4 of 4 per run). Reds nofire and REACH_BASEGUN_CONTROL=nodamage: FAIL.
- FT-DAMAGE PASS: 300 heavy -> 300; soldier round 40 -> 12; a burst 4 m off -> 152; damaged goes quiet; wreck; the other turret stays intact. Red nodamage: FAIL.
- FT-LOS PASS: own walls stop 0 rays; clear arc through east 65 deg (v0) / 60 deg (v16). Neighbour Air Pad and Reactor hexes block beyond ~100 m (a layout fact). Red inside (muzzle inside the ring): FAIL.
- FT-WALK PASS: 630 player-capsule walks round the turrets, 0 locks (plain box control: 0). Red blade (a thin sharp blade added): FAIL, 2 locks.
- FT-HOOKS PASS: the stand-in carries the 5 patched VEHDMG lines byte for byte.
- NOT run: anything in the real game. Rim ON ground under the foot, real-world overlap, live waves: probe_fort.gd (PC row).

## Ready to fold in on the PC? (steps)
Yes, behind the switch: APPLY.md steps 1-4. Run probe_fort.gd ON + OFF with REACH_DESERTRIM_V67=on, then the 6 reds. Ship ON only after FORT-GROUND passes on Rim ON (the stand-in ground is flat; the foot may float or sink if the Rim lifts that spot).

## Costa said
"No crew needed for these auto turrets only 2 at the start for the fortress hex not at every corner." (8 Dec, via the job)

## Questions / blockers (max 3)
1. Placement: Astra's spot is centred on the corner and clips the post and walkways. I moved each turret 2.75 m outward (outside the wall corner). OK, or should the corner kit piece be removed for these two corners instead?
2. Damaged (30% hp) = silent until wrecked (no repair). OK, or should it keep firing until wrecked?
3. Amalgam AI does not pick the turrets as targets (they only take incidental hits and splash). Add them to the AI target list (needs an AIBUDGET row) or leave as is?
Known gap: LAN joiners don't see turret shots or hp (mirror only skips the sim).

## Proposed next job
PC: probe_fort.gd rows (Rim ON) + reds, then the V68 cut with fortturret_v68 ON in the bats.
