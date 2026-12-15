# F8 (refill 16): ci/verify.sh runs the v68-v70 gauges (Gemini CRV-03 area 15 "ci/verify.sh omits v68-v70")
Base 11273cdc (cloud tree /home/user/w/n9). Diff v70tier_on_11273cdc.diff (sha 6f40e218, 6 files, tests/CI only), git apply --check CLEAN on 11273cdc and on 11273cdc+v6.

## What
- `GODOT=... ./ci/verify.sh --v70 [-j N]` runs ci/v70_tier.py: every row of ci/v70_tier.tsv ON (gauge must PASS) and on its red (must FAIL, or match a 5th-column regex for gauges whose red mode prints PASS when the attack gets through: the EE1 gauge). Prints VERIFY: PASS|FAIL (v70 tier).
- ci/v70_tier.tsv: 112 switches = the U6 gauge run's OK class (CRV17C/Q14R5/U6/GAUGE_RUN.md) + stamptri, re-run here. Rows that need art, a renderer, a LAN pair or long timing stay PC rows (header says so; rockcell left out: SKIP headless).
- Verdict = the gauge's own last summary line (RESULT/VERDICT/ALL/<TAG>: PASS|FAIL|SKIP) + rc; cloud nil-art SCRIPT ERRORs don't decide it (ERRSMOKE gates those).

## Real finds (gauges that broke since U6, fixed, tests only)
- rockall gauge: its stand-in rocks have no drawn art, so drawnbody_v70 (ON in v4) gave them no collider: NEARHOST/NEARJOIN/SOLO FAIL. Gauge now pins REACH_DRAWNBODY_V70=off for its own process. ON PASS, red (--control=off) FAIL.
- heldtoken gauge: stand-in HELLOs are dropped by lanbind_v70, so it hung after row TOKEN (timeout). Gauge pins REACH_LANBIND_V70=off. ON PASS, red FAIL.
- Seven EE1 rows (blastbudget, chatrate, drivepace, hitbudget, inputflood, renamelock, smallbudget) + seatbool, wreckdig, shellair had red arms the U6 runner guessed wrong (inverted '-- red', '--want=on'); rows now use the gauges' documented reds.

## Checks (measured, cloud, 11273cdc)
- Full tier: tier_run_GREEN_112.txt: GREEN 112/112, rc 0 (logs tier_logs.tar.gz). First run before the fixes: tier_first_run_before_fixes.txt (RED).
- Red of the tool: `python3 -I ci/v70_tier.py --tier ci/v70_tier_red.tsv` (an inert red + an ON that fails) -> RED 2/2 bad, rc 1.
- Run time ~10 min at -j 3 on 4 cloud cores.
No game switch (CI only), so no PLAY_SAFE line.

## Owed
- PC: run `verify.sh --v70` on the PC tree with real art (expect the same 112; then add the PC-only classes as rows there).
