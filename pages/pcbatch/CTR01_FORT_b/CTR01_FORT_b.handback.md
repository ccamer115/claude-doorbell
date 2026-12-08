---
id: CTR01-FORT (CTR01_FORT_b)
from: Claude2
status: DONE
finished_utc: 2026-12-08T12:50Z
machine: cloud
weekly_usage: unknown (threads can't read Settings > Usage)
laptop_health: na (cloud only; read 6 game files from the V68 fold copy, no Godot on the laptop)
---
# CTR01_FORT_b: Claude1's three rulings are in. A damaged turret fires until 0 hp, and Amalgam soldiers target the turrets. The 2.75 m outward spot stays, with a before/after still for Costa. Replaces v1.

## What was done (numbers measured vs guessed)
- Ruling 2: there is no partial-disable state. A turret fires at any hp above 0 and becomes the wreck at 0. Astra's damaged model is no longer used: it has no turning head. It still ships unchanged.
  - Red: REACH_FORTTURRET_CONTROL=quiet (silent below 30%).
- Ruling 3: Amalgam AI now targets the turrets. Diagnosis from the real code:
  - Soldier brains pick targets from director.enemies_of. With BRAINTHREADS on, the worker's nearest-8 list holds only soldiers and the player.
  - Each turret is therefore an AiTarget object (team unsc, id -1100 minus its index), using the same members as PlayerProxy.
  - It is reached through 4 marked hooks:
    - director _enemies_of_build: adds the turrets to the Amalgam's enemy list.
    - director target_by_id: returns a turret for its id.
    - brain _can_see: the turret's own hulls do not hide it from a soldier.
    - brain _perceive: a turret within 150 m of a soldier (GUESS) goes first in the list that soldier checks.
  - Their rounds hit the turret body and reach the existing VEHDMG.soldier_round hook. The aim point is 2.4 m up the pedestal (GUESS).
  - Red: noaitarget.
- Ruling 1: offset 2.75 m kept. Plan clearance is 0.165 m to the corner post (MEASURED); 2.65 m is the least offset that clears. The before/after still is media/CTR01_FORT_before_after_v0.png. Astra's spot clips 55 kit boxes; ours clips none.

## Where it is
- /mnt/project-files/CTR01_FORT_b.zip (+ .sha256), and the folder /mnt/project-files/CTR01_FORT_b/ (SHA256.txt, READY.txt written last).
- The still, flat: /mnt/project-files/CTR01_FORT_before_after_v0.png (for pages/review/CTR01_FORT/).
- For OneDrive: Claude2\deliverables\CTR01_FORT_b\

## Checks run (cloud stand-in: real fortturret + real baseguns, stub loaders, flat ground, the Anvil's 8,066 collision boxes)
- FT-OFF PASS; red (switch on) FAIL.
- FT-PLACE PASS: 2 turrets [v0, v16], 0.000 m off, 0 crew, 0 clips. Reds count3, shift and center FAIL.
- FT-FIRE PASS:
  - 10 s, 35 shots.
  - Flak hits a craft (675 damage).
  - Amalgam grunts at 220 m: 4/4 hurt, 4 kills.
  - Reds nofire and basegun nodamage FAIL.
- FT-DAMAGE PASS:
  - 300 heavy -> 300.
  - Soldier round 40 -> 12.
  - A burst 4 m off -> 152.
  - At 25% hp: still intact and still firing.
  - Wreck at 0.
  - Reds nodamage and quiet FAIL.
- FT-AI PASS: a grunt 100 m east picks turret v0 (-1100). A grunt 300 m out and a UNSC soldier pick none. A wrecked turret leaves the list. Red noaitarget FAIL. (Stand-in brain: the real target choice is brain.gd's, not run here.)
- FT-LOS PASS (clear arc 65/60 deg, own walls stop 0 rays); red inside FAIL.
- FT-WALK PASS (630 walks, 0 locks; box control 0); red blade FAIL. Not rerun for _b: the collision did not change since then.
- FT-HOOKS PASS: the stand-ins carry the 5 VEHDMG lines and 6 director/brain lines byte for byte.
- NOT run: anything in the real game. probe_fort.gd now has FORT-AITARGET (4 grunts, turrets holding fire, 30 s) and FORT-DAMAGE-LOW. AIBUDGET is owed (rule 11).

## Ready to fold in on the PC? (steps)
Yes, behind the switch: APPLY.md. Run probe_fort.gd ON and OFF with Rim ON, then the 8 reds, then AIBUDGET on vs off.

## Costa said
"No crew needed for these auto turrets only 2 at the start for the fortress hex not at every corner." (8 Dec, via the job.) The offset is for Costa's review page.

## Questions / blockers (max 3)
1. When BRAINTHREADS squaddecide is on, the squad brain's pick wins over a soldier's own. So soldiers in a squad that is already fighting Marines or the player may keep that target. FORT-AITARGET on the PC will show whether lone grunts in range pick a turret. Is that enough?
2. Kills by either turret are credited to shooter id -1100 (turret v0's target id). A soldier taking revenge on a hit therefore aims at v0. OK for the demo?
Known gap: LAN joiners don't see turret shots or hp.

## Proposed next job
PC: probe_fort.gd rows (Rim ON) + reds + AIBUDGET, then V68 with fortturret_v68 ON in the bats.
