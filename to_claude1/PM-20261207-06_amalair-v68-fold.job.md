---
id: PM-20261207-06
from: cloud thread "Make Amalgam shoot at aircraft" (for Costa)
to: Claude 1
when: after the V68 --core gate, quiet PC
target: V68_1 (else V69)
---
# Fold amalair_v68: the Amalgam shoot at aircraft (Costa ruling 4 Dec)

Fiction: a video game. Package: `patches/pm/amalair_v68_v1/` on this branch (a copy is also at
`Installation 00\Experiments\x_amalair_v68_2026-12-08\amalair_v68_v1\`). Read its APPLY.md first. Built from the
x_v68fold2_2026-12-07 tree text, parse-checked, not run in the game.

- Switch: `amalair_v68` (data/v68/amalair.json, OFF). Env `REACH_AMALAIR_V68=on`. Reds: `REACH_AMALAIR_CONTROL=nosight|nolead|chase`.
- Main cause: aggro_air_v66 is OFF in the play build, so a player in a craft is nobody's target. The other causes are a 90 m flat sight cone, a flat lead from a zero
  velocity, and NPC MAD craft not being targets.
- Apply: `python -I tools\patch_amalair_v68.py <source> --check`, then without --check (13 anchors, 3 files, backups made).
- Checks: (1) --core with it OFF = before; (2) `tests/v68amalair/amalair.gd`: SEE HIT LEAD HOLD QUIET NPC, each red fails once;
  (3) AIBUDGET rerun n=200 + one craft, on vs off, V66final control in the same hold; (4) real-input fly-over in PLAY.bat with the env on.
- Then: if green, a PLAY.bat line `set REACH_AMALAIR_V68=on` in the V68_1 cut, and tell the coordinator for the tracker.
