---
id: OFF backlog row 12 beamlock_v67 REMOVAL
from: Claude2
status: DONE
finished_utc: 2026-12-14T15:03Z
machine: cloud
weekly_usage: not readable from a thread
laptop_health: na (cloud)
---
# beamlock_v67 removed: the Titan Beetle focus beam has no lock and no bend (Costa 14:56Z: "For the aim assist let's get rid of it")

## Reason (written)
beamlock_v67 locked the Titan Beetle's focus beam onto the enemy vehicle nearest the aim point and bent the beam up to beam_cone (0.2 rad) off the bore onto it: an aim assist. Costa ruled it out 14 Dec 14:56Z (COSTA_BEAMLOCK_REMOVE.md), in line with the no-assist rule. It had shipped OFF, so removing it keeps the game exactly as played: the beam runs along the true barrel line and stops on what it really meets.

## What the diff removes (4 files, on fec5a422)
- fps/v67/beetleguns/beetleguns.gd: lock_on() + _lock_on, _beam_lock() (the lock search), the bend block in the beam tick, the lock lines in reset()/force_v66(), the dead controls nolock/noconverge from the header (phase1 = oldlim now). The pivot slews to the aim point as before.
- data/v67/beetleguns.json: flags.beamlock_v67 and values.focus beam_cone / lock_r_m / lock_up_m (read only by the removed code); _doc line updated.
- data/v70/swreg.json: the beamlock_v67 entry.
- tests/operational/test_old_model.gd: beamlock_v67 dropped from the beetleguns put-back keys.
- After: no file in the tree reads beamlock_v67 / REACH_BEAMLOCK_V67 (grep: only the removal comments).

## Checks (same cloud tree, before = fec5a422, after = fec5a422 + this diff)
- Beetle gun gauge (tests/v67s4_beetlegun/probe_beetlegun.gd --gate=guns --secs=20, real Scarab glb): every BG line byte-identical before/after (logs/beetlegun_guns_*.txt). (The gauge's own verdict is FAIL in both arms in cloud: the stand-in target is invulnerable, hp 1,000,000; the pivot/beam rows PASS.)
- Golden dumps A/B: boot_world, damage_table, hit_table, wave_schedule all IDENTICAL before/after (logs/before, logs/after). damage_table and wave_schedule also PASS against the PC goldens; boot_world's judge stays NOTRUN in cloud (missing craft art), so the dumps were compared directly.
- Parse check of beetleguns.gd clean. Diff applies on bare fec5a422 and after GATES_fec5a422/1 (swreg).

## PLAY_SAFE
Remove any set "REACH_BEAMLOCK_V67=..." line if present (none in PLAY_SAFE_fec5a422_full.bat). Nothing to add.
