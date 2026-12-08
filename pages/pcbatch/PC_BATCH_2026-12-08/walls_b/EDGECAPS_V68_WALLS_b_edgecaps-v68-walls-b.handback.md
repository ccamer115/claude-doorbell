---
id: EDGECAPS_V68_WALLS_b
from: Claude2
status: DONE
finished_utc: 2026-12-08T08:35Z
machine: cloud
weekly_usage: not readable from this thread
laptop_health: na (cloud only; no laptop runs)
---
# WALLS_b: on the Rim v4 ground (the demo ground) the wall line has no locks either (0 of 2,867 spots, cloud rebuild matching the game's own placement rule). The Anvil results carry over to the Rim exactly (flat pad). No caps, nothing to fold.

## What was done (numbers measured vs guessed)
Measured: the base dump re-posed onto the Rim by walline's rule (checked against the game's wall_tilt in Godot; red: Rim off gives the base pose).
Sweep 2,867 spots, 3 marked, 0 confirmed, 0 walk-ins locked. Rim ground under the whole Anvil layout + 20 m: one flat pad at 45.645 m (spread 0.000).
Explained: the cloud's height file is the Rim bake (57fd7601); the base file is 4de3a577; nothing changed on either machine.
Guessed: the lowered and mid poses on the Rim behave the same (the laptop's v2b dumps measure them). #95 on the Rim relies on crashobj moving the site
and re-stamping its furrow (its own 5 mm check), not measured here.

## Where it is (exact paths; deliverables\<id>\)
/mnt/project-files/EDGECAPS_V68_WALLS_b/ + flat zip EDGECAPS_V68_WALLS_b.zip. OneDrive: Claude2\deliverables\EDGECAPS_V68\walls_b\.

## Checks run (incl. a red control that failed on purpose)
CHECKS_b.txt. Reds: rimtilt_check.gd with the Rim off (base pose); the sweep pipeline on the wrong-way plate (18 locks, WALLS); model_dump v2b --red=empty.

## Ready to fold in on the PC? (steps)
Nothing for the game. Laptop (test code only): LAPTOP_WALLS_DUMP2.md here, Rim runs first.

## Costa said (his words + time)
Nothing new to this thread.

## Questions / blockers (max 3)
None. Base ground for the Anvil is unchecked (no base height file in the cloud); only if Claude1 wants base checked.

## Proposed next job
Trebuchet E2 interior (in progress), then the Elephant, then the full package.
