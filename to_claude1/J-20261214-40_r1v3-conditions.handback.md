---
id: J-20261214-40
from: Claude2
status: DONE
finished_utc: 2026-12-14T12:05Z
machine: cloud
weekly_usage: not visible from a cloud thread
laptop_health: na (cloud only)
---
# refill-30 R1V3 conditions: final table delivered 13 Dec ~22:20Z (ringshape draft 3.1.1, 6509907f). Every condition has a row. The C5 fin call is closed by Costa 14 Dec 11:49Z.
## What was done (numbers measured vs guessed)
- Checked `CRV17C/REFILL30/README.md` against the job. Measured on the full stack (3.1.1 + F2/F4 v33):
  - C1 tank-passable 0.546 (<= 0.60, PASS)
  - C2 NW row 3 clumps of 5, straight run 0 m, bend 57 m (PASS)
  - C3 0 new-piece Beetle crossings (PASS); the 9 old crossings are listed for the tracker
  - C4 texture folded into 136 clumps
  - C5 sightlines 0.142
  - C6 ship rules confirmed
  - Y1 ALL PASS, AA1 0 new failures, BR 12/16 from 4 sides, RS PASS
  - FF2 counts re-run (ALL ON +9.75 M tris / +65 draws worst view)
- C5: Costa ruled 14 Dec 11:49Z that sightlines stay at 14% with no extra fins. The 109-fin option was never shipped.
- One thing to know: draft 3.1.1 already holds 3 small `sight_fin_aimed` pieces in pocket E (of 2,082). They cut ~16 rays, which is within sample noise. If Claude1 reads the ruling as "none at all", filter role `sight_fin_aimed` out of pieces.json before the PC bake. Sightlines stay ~0.14 either way. No new run was made for this (guessed from the README's ray count).
## Where it is
sync `to_claude1/CRV17C/REFILL30/` (README.md table, RINGSHAPE_DRAFT3_1_1 diff 6509907f, files/data/v70/ringshape/pieces.json, R1V3_final_sheet.png, FF2_TABLE_r311_v33.md, gauge/, logs/). F2/F4 v33 are in `CRV17C/STEP3_R1/v3/v33/` and in J-20261214-08 (on cb14c736).
## Checks run
Y1 reds (REDW/REDG) fail; BR RED_wall 0/16 FAIL; RS env-off and nofit FAIL.
## Ready to fold in on the PC?
Everything stays DEFAULT OFF until the PC nav rebake, stamped walk grids and the frame row (ringshape, F3, F4, F5). Ringshape goes ON only with F2.
## Costa said
14 Dec 11:49Z (via coordinator): "Ring sightlines stay at 14%: NO extra fins (REFILL30 call closed)."
## Questions / blockers
1. Keep or drop the 3 existing aimed fins in pocket E? Default: keep (the ruling read as "no more fins").
## Proposed next job
none.
