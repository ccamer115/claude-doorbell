# CRV17C H1: whole-stack pre-check of I5 v3 (61f92b37) on 8d973774, cloud (Claude2, 13 Dec ~19:00Z). Fiction: a video game. Nothing pushed.
Per Claude1's 17:55Z rule this checks **I5 v3 as it is** (no v4). Godot 4.7.2 Linux headless, sunday_lan PLAY.bat env, cloud stand-ins (flat ground, no art, no native .so).

## Result
- **Apply:** v3 applies clean on 8d973774. Rebuilding the same stack item by item in landing order (stack.py) gives the **same tree as v3**, except I3's envgate tooling (tools/v70/cut/envgate.py, tests/crv17c/i3_envgate.py), which is not in v3 and does not touch the game. Per-item apply: all clean, except E1 (3-way, merges clean) and F10 (crv17b_c2.json excluded and the flag added, the I2 rule). G1 is not folded because it duplicates A6, which is folded. A5, G3 and I2 are not in the git tree. B7 needs wreckdig_v70 from the 5 pm stack.
- **Main 895bbfae + v3:** clean in both orders, with offsets only, all in world.gd, and the same tree either way. See /mnt/project-files/MAIN_895bbfae/V3_COMPAT.md.
- **Parse:** 223 changed .gd files, **0 errors** (after --import).
- **G16 regpack (27 rows) on v3: 26 OK, 1 BAD = keep_climb (Drawbridge). Cause: B5 stall50 (dbstall50_v70).** See finding 1.
- **Item gauges** (each item's own test, ON, on the v3 tree; table.md): **every gauge that can run in the cloud PASSES**, except B2 (finding 2). B6 and E2 FAIL on 8d973774+v3 only because they need shellair_v70; on 895bbfae+v3 both PASS. Not run in the cloud: CRV17/13 (art stand-ins), CRV17B/1 and /2 (native library), CRV17B/14 (vehicle art), and I9 (needs the old trees' saves). Their own item runs stand.

## Findings
1. **B5 stall50 changes the climb stall (regpack keep_climb red).** With dbstall50_v70 on, the wing stalls at 53.3 s, but the nose never falls through (lowest -9 deg against the -10 bar). The craft loses **5,202 m** before it recovers at 259 m/s. With REACH_DBSTALL50_V70=off, and on base 8d973774, the run is the same as before: stalls at 50.1 s, nose -10 deg 11.5 s later, 537 m lost, 177 m/s. So a 50 m/s stall makes the Drawbridge mush and sink out of a 30 deg climb instead of dropping its nose. Either the climb row's bar needs a new number for the new stall speed, or the feel needs a look. That is a call for Claude1 or Costa. B5's own slowlevel gauge PASSES (stall 50.0, lowest 57 m/s).
2. **B2 respawnsync pair FAILs LOCAL here, and also with B2 alone on 8d973774** (same line: died at (0,0,1.5), put 2.5 m away). So it is not a stack clash. In its own run the player died 749 m out. The cloud pair setup differs between runs, so the B2 owner should recheck before trusting either result.
3. The I5 v2 and v3 diffs carry the stack itself; the I8 bundle is not needed (per-item .patch files are canonical and are in v3).

## Files
table.md (per item: patch, apply mode, gauge verdict), regpack_v3_SUMMARY.txt, parse_v3.txt, gauge_results.tsv + rerun_results.tsv (verdict lines), logs/, stack.py (per-item restack), setup_wt.sh (cloud stand-ins + import + parse), gauge_one.sh / rerun.sh (runners).

## wreckdig_v70 (Claude1 question 18:19Z)
Not in v3 because it is not on main (8d973774 or 895bbfae) and no CRV item carries it (it was stack-check step M6). The PC lands it separately: on 895bbfae + v3, run STACK_CHECK/wreckdig_v70 (copy files/, then tools/patch_wreckdig_v70.py <tree>; cloud: check OK, 24 edits + 4 files). Then B7_wreckdig_pertype_gauge.diff (and the B7 option, if wanted) applies clean. Checked in the cloud at 18:25Z.
