# P3 swreg owner fill: first 250 default-owner entries (Claude2 cloud, FF3 thread, ~07:40Z 15 Dec)

Base: PC main 40c89b29 swreg (1029 entries still carry the default owner "Claude1 (PM; default owner ...)": 915 switches + 114 control arms; the refill said 813, which was an older count).
The first 250 in file order (switches aaridge_v68 .. drbc12turret_v70 area): 162 filled, 88 left at the default (no evidence found).
Diff: P3_swreg_owners.diff (owner lines only, 162 changed; git apply --check clean on plain 40c89b29). Table: P3_owners_250.tsv (key, proposed owner, basis, evidence, times named in Claude2 handbacks). Script: p3_owners.py.

## How (and how honest)
git log/blame is no use here: the cloud repo history is rebuilt from applied diffs, so every line "belongs" to the diff that brought it. Evidence instead, per entry:
the switch's data _comment, its gauge header, and the fps/client/sim lines that read it (REACH_<KEY> or "key"), plus the Claude2 handbacks (QUEUE_NEXT/*/HANDBACK|STATUS, MAILBOX_2026-12-14/*/out, CRV04/D/OFF).
Every filled owner says its basis in the owner text, e.g. "Claude1 (P3 15 Dec owner fill, GUESS: born v54, before Claude2 joined (~v65, 28 Nov); evidence: -)".
| basis | count | strength |
|--|--:|--|
| only Claude2 named in its comments | 9 | medium (named, but could be the requester) |
| only Claude1 named | 16 | weak (Claude1 is often the requester, "Claude1 18:21Z said") |
| both named | 3 | weak |
| J- job id in comments (J- jobs went to Claude2) | 16 | guess |
| pre-mailbox lane/session tags (S-2026-10-.., lane/.., lead, D-V..) | 60 | guess |
| born v64 or earlier (before Claude2 started ~28 Nov) | 45 | guess |
| named 2+ times in Claude2 handbacks (built or flipped there) | 9 | guess |
| CRV17/17B/17C items (Claude2 cloud work) | 4 | guess |
| no evidence: default kept | 88 | - |
The gate stays honest: swreg check is GREEN, nothing claims certainty, and any owner can be corrected by Claude1 (they know the account 1 lanes).
