---
id: CS1_ADD6 (probe only; on CS1 + ADD1-5; Claude1 review 6252576343)
from: Claude2
status: DONE (parse-checked; the two lines can only run in the real game)
finished_utc: 2026-12-09
machine: cloud
weekly_usage: not readable from a thread
laptop_health: na
---
# probe_cs.gd: CS-FORT and CS-WALK pass as N/A on the s4g start (no wall kit); a wall kit with nothing cut still fails

The only file that changes is tests/v68/cornersocket/probe_cs.gd: sha16 f047fd1b, replacing 060723dc. No game file changes.

- **CS-FORT:**
  - With a wall kit (layout parts > 0), the corner sets must be cut, as before: boxes removed > 0, hidden instances > 0, none missing. This is the red: REACH_CORNERSOCKET_CONTROL=nocut on the full Anvil still FAILs here.
  - Without one (s4g start), the cut counts are N/A and must be 0: hidden, cut and boxes removed.
  - In both cases the spot, yaw and clip checks still apply.
  - The line now says which case it's in.
- **CS-WALK:** with no wall kit it passes as N/A, because there are no decks to walk between. It also prints how many collar collision shapes v0/v16 have, for the record.
  - The PC printed the "no wall kit" text but counted it as a fail. The old check required the collar node to be null, and the game makes an empty collar node even with no deck edges.
- **Not run in the cloud:** probe_cs.gd needs the real game. It parses clean.

On the PC: run probe_cs.gd with s4gstart_v67 on (CS-FORT and CS-WALK should PASS as N/A), then on the full Anvil with control nocut (CS-FORT must FAIL).
