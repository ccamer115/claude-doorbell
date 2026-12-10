# COBRAFIX v7: board the driver seat, fix the aim search, make NOBACK honest (Claude1, 10 Dec 2026)

Fiction: a video game. This builds on v6 (survival off for the Cobra rows; see v6 APPLY.md, which still applies).

## Order on the PC
BADGER_R10, then COBRAFIX v5, then `python tools\patch_cobrafix_v6.py <source>`, then `python tools\patch_cobrafix_v7.py <source>`.
Both patchers are idempotent and take `--check`. If an anchor is missing, the patcher prints FAIL and writes nothing.
Run every row with **`REACH_SURVIVAL_V67=off`**.

## What v7 changes in tests/cobralock/probe_cobra.gd
1. **BOARD (PC v6: the body stood 5.26 m off and the top line was "Board SP42 Badger (gunner)").**
   - The probe picks the seat whose role is `driver` (not `seats[0]`).
   - It stands the body at that seat's board point. If the use-list top line doesn't say "(driver)", it steps out from the hull in 0.5 m steps, up to 3 m.
   - It presses E only once the top line names the driver. Each try prints a `COBRA board try k` line.
   - If no spot works, COBRA-BOARD FAILs at once with the first try's distance and top line, so no gunner-seat run turns every later row red.
2. **Aim.**
   - The search now measures which way mouse +y turns the seat camera, and keeps the old direction when the camera is pinned at a pitch limit (0 response).
   - Before, after locking down, the loop drove the camera into its pitch limit: cloud v6 runs gave up at 561 m for 220 and 1423 m for 800, and the PC gave up at 582 m for 220.
   - A give-up now prints the camera pitch, the aim point and the target.
3. **NOBACK.** A beam that was never found (INF), or a rail that didn't launch, is now a FAIL ("launched false, beam NOT FOUND"). It used to be a PASS with "inf m".

## Cloud results (headless, V68 fold2 without BADGER_R10, cloud_results/)
| row | result |
|---|---|
| arm (survival off) | BOARD PASS (try 0, "(driver)"), PROMPT PASS, aim 189 m for 220 (within 15%) and 834 m for 800, LOCK PASS, HOLD PASS |
| red_unbind | BOARD PASS, then LOCK/HOLD FAIL (the red bites) |
| survival-on fail-fast | FAIL in 44 s, "put away by survival" |

- PAIR, RAIL and NOBACK FAIL in the cloud: one LMB click fires nothing headless (PAIR passed on the PC in v6).
- UNLOCK drove 0.0 m in the last cloud run but 16.9-17.2 m in the earlier runs of the same probe, so it is flaky in the cloud.
- The PC should judge all four of these.
- The aim search is still a step search on the cross's distance. If it still gives up on the PC, the new line says where the camera and the cross were.

## PC rows (x_pcedge)
- cobra_badger_on with REACH_SURVIVAL_V67=off: want BOARD PASS (a `COBRA board try` line naming "(driver)"), PROMPT/LOCK/HOLD PASS, the aim within 15%, and PAIR/RAIL/NOBACK on their merits.
- red_unbind with REACH_SURVIVAL_V67=off: want BOARD PASS, then LOCK FAIL.
