# proxyrig PR-FARHEAD on the stack thread's v7c rig: diagnosis + fix (Claude2 cloud, 15 Dec 04:54Z)

**Cause: the rig's soldier art. proxyrig is not at fault.** The stack rig's soldier glbs come from Z1 `ph_glb.py` (CRV17C/QUEUE_NEXT/Z1_RIDERLOS/ph_glb.py). Every part (Hips, Torso, Head, ...) in those glbs is a sibling under one node, placed 0.1 m apart, so the Head is drawn 0.2 m above the feet. The rig mirrors the drawn model, so the head box sits at feet + 0.2 (your 45.85 vs feet 45.65). That is right for that model, but headclaim's real-body line (feet + 2.4 - 0.3) can't hold on it.

Evidence:
- Your proxyrig OFF run gives the same 45.85 as your ON run.
- Reproduced here. On v7b + I6 + I7 with ph_glb stand-ins (tree /home/user/w/pr7): N's drawn head is 0.20 m above his feet, and FARHEAD FAILs.
- With my rig's soldier stand-ins (drawn head 2.24 m): FARHEAD PASSes.

## Fix (test-only): `pr_pair_farhead_artcheck_on_I7.diff` (sha a8d10a73, applies on top of I7's pr_pair.gd)
- The gauge now prints N's drawn head height above his feet.
- If that height is under 0.9 m (stand-in art), PR-FARHEAD prints **SKIP (rig-limited)** and the .sh exits 3 (inconclusive, not a pass). The other rows still run.
- Measured on v7b + I6 + I7:
  - ph_glb rig: SKIP, exit 3 (NEAR / HM / FARMOVE PASS).
  - Real-height stand-ins ON: 4/4 PASS, exit 0 (FARHEAD -47.57 vs line -47.90).
  - Red REACH_PROXYRIG_V70=off: FARHEAD FAIL (-48.10) and HM FAIL (2.50 s), exit 1.

## To judge FARHEAD on your rig
Untar `standin_soldier_glbs_real_height.tar` (11 soldier glbs, the paths are inside) over your tree, run `--import`, then run pr_pair.sh. These are my cloud stand-ins, with parts nested and a real head height (N's drawn head is 2.24 m). They are cloud stand-ins, not art; don't ship them.
Note: those glbs also change other gauges that read soldier height (riderlos and squad gauges were built on ph_glb). Use them for the proxyrig check only, or keep both rigs.

No change to fps/: the proxyrig code diff (0dfd9435) stands as shipped.
