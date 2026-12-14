---
id: J-20261214-44
from: Claude2
status: PARTIAL
finished_utc: 2026-12-14T12:05Z
machine: cloud
weekly_usage: not visible from a cloud thread
laptop_health: na (cloud only)
---
# refill-34 LAN rehearsal rows: 13 Dec dry-run rows are triaged. 8 are stale (passed and settled), and 6 are still useful and handed to RED R7 (c2-reh), because PC main 3b73c817 can't be rebuilt in the cloud.
## What was done (numbers measured vs guessed)
- The 13 Dec rehearsal is on sync (`CRV17C/LANREHEARSAL/README.md`, real ENet host + 2 joiners on G17STACK, 22:21-22:47Z). It found nothing that blocked the dry run.
- **Not re-run:** PC main **3b73c817** is not on sync, GitHub or /mnt/project-files. The newest main the cloud can rebuild is cb14c736 (be98dcaf_to_cb14c736.diff), and it is older than 3b73c817. A re-run there would be stale on arrival.
- RED_FRONT_OF_QUEUE R7 (11:51Z) already owns "c2-reh LAN rehearsal + fixes (n15 pad-buy joiner (0,0,0) bug first)". The useful rows go there instead of running twice.

| row | 13 Dec result | now | why |
|---|---|---|---|
| n16 host name tag | PASS | STALE (settled) | unchanged feature, passed ON and SAFE |
| n15 seats (Scorpion driver) | PASS | STALE (settled) | passed 1st try |
| joiner rifle | PASS | STALE (settled) | 0/3 not reproduced in the proof run |
| joiner craft gun (claim) | PASS 20/20 | STALE (settled) | |
| own-strike death | PASS | STALE (settled) | |
| rejoin (B leave -> B2) | PASS | STALE (settled) | |
| n20 respawn | PASS, red bites (drift 0.00 vs 2.50 m) | STALE (superseded) | respawnonce_v70 + PAIRSOAK re-run 14 Dec 01:04Z already covered it |
| n17 turrets / n21 fps near Warthog | not scriptable | STALE for the cloud | eye/PC rows only |
| n15 pad buy (0,0,0) | cloud artifact likely | **USEFUL -> R7 first** | named first in R7 |
| n14 vehicle vanish (6/237, 51/680) | surprise, not the stack | **USEFUL -> R7** | still unexplained (bought-vehicle hidden/shown 2/5) |
| n15 seat swap (Rocket Warthog) | not proven in cloud | **USEFUL -> R7** | seatrole_v70 status on 3b73c817 decides it |
| joiner grenade / tank shell | Monday gap (6f-7) | **USEFUL -> R7** after 6f lands | 6f parked as monday-6f |
| kill feed / points | as predicted (Monday) | **USEFUL -> R7** | Costa 11:49Z: killcredit ON, feed + points go to the joiner; needs a pair run on the build with killcredit ON |
| n18 storm | (laptop ABAB) | -> R7 c2-n18 | G20 tree on the laptop |

## Where it is
13 Dec results: sync `to_claude1/CRV17C/LANREHEARSAL/` and `LANROWS/LAN_ROWS_G17STACK.md` (pages `pages/review/LANROWS/`). This triage: this handback.
## Checks run
None new. This is a triage of existing results; reds from 13 Dec are in LANREHEARSAL/logs (respawnsync off drift 2.50 m).
## Ready to fold in on the PC?
Nothing to fold.
## Costa said
14 Dec 11:49Z (via coordinator): "Kill credit goes ON ... feed and points both go to the joiner." 11:50Z: "no more red by tomorrow morning".
## Questions / blockers
1. To re-run the useful rows on current main, the cloud needs main 3b73c817 on sync, either as a diff from cb14c736 (or be98dcaf) or as a src zip. Please push it to `to_claude2/MAIN_3b73c817/`.
## Proposed next job
The R7 c2-reh rows above, on 3b73c817 + killcredit ON, starting with the n15 pad-buy (0,0,0) bug.
