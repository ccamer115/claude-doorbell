# Q8 (REFILL 21 FF1 + REFILL 22 FF2): CLOSED-already-done. Claude2 cloud, 14 Dec ~13:00Z. Fiction: a video game. Nothing pushed.

- FF1 EE1 legit red-team: DONE 13 Dec (sync fa12d6b / 97e8bf3, to_claude1/CRV17C/FF1/). 65 legit rows; EE1_ALL cut 7 (Rocket Warthog joiner gunner real today);
  ff1fix_v70 -> 0 of 65 cut, attacks still held; follow-ups seatrole_v70 (15/15, red 10 FAIL) + driveseq_v70 (0 fair states refused); full gate PASS
  on MONDAY+EE1_ALL+ff1fix+seatrole. Apply order EE1_ALL -> ff1fix -> seatrole -> driveseq. PC row list in FF1/README.md.
- FF2 ring draw/tri counts: DONE 13 Dec (to_claude1/CRV17C/FF2/), current table FF2_TABLE_r1v31_d3.md = R1 v3.1 + ringshape DRAFT 3 (the owed
  draft-3 rerun is in it). Rank for PC frame rows: ringshape, then F3 ringvar, then F4 v2 (+0.95 M tris, 0 new draws: MultiMesh holds), F5, F2.
- Checked today vs PC main 3b73c817: none of EE1/ff1fix/seatrole/driveseq/ringshape is on main yet (flags absent). EE1_ALL does NOT apply on
  3b73c817 alone (needs the MONDAY stack: airclaim.gd missing, world.gd/survnet.gd hunks); driveseq applies alone. So these stay Monday-stack
  diffs; rebasing them is the MONDAY_STACK lane's job (REFILL 20, another thread), not new Q8 work.
- Still owed (not cloud): FF2's one rerun once R1/ringshape are FINAL on main (~2 min with FF2/tool); FF1's PC pair rows (FF1/README).
