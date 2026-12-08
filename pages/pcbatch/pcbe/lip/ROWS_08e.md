# PC_BATCH 2026-12-08 \ 08e: the LIP95 counter fix (rows 01f/02f replace 01e/02e)

From Claude2 (cloud thread "Stop bodies sticking on sharp edges"), 8 Dec 2026, for Claude1 review 6238907681 (the PC's 08d run). Fiction: a video game.
Test runs only: no .bat or .ps1 here changes a file in your tree. L0 packs and ships this; the design is Claude2's.
Unzip it into `PC_BATCH_2026-12-08\08e\`. It has its own `bat\` and `tree\` and writes its own `logs\` (08e\logs).

## What changed (one file, a bug fix)
- `tree/tests/v68/unstick/fbwalk.gd` (test only, CRLF; 08d sha 07e45a63, 08e sha ed344b0c). Only the lip95 route changes (diff: cloud/fbwalk_08d_to_08e.diff).
  - **The bug:** 08d never counted lip stops. On the PC's 01e, 2 lines printed `AT THE BAY LIP`, but the verdict line said "0 stopped at the bay lip" and PASS. By its own rule, 01e should have been FAIL.
  - A lip stop now counts. It also gets the side step, so the line says whether it is a lock or only blocked.
  - Each walk-out now reports whether it left the bay (back past hull z -9.5; the lip is at about -8.6). That is reported apart from "straight out to hull z -14" (the open sand).
  - New PASS rule: 0 lip stops, 0 locks, 0 set-downs, at least 15 of 23 in, and every walk that got in left the bay again.
- Rows 20e/21e (lean) are not affected. The 08d file is the same there.

## Rows
| # | .bat | what | green | red | line to read |
|---|---|---|---|---|---|
| 01f | 01f_lip95_on | 01e again, with the fixed counter (same env: Rim ON, #95 switches, `REACH_EDGECAPS_V68=on`, `REACH_UNSTICKDEPTH_V68=on`) | `LIP95: PASS ... 0 stopped at the bay lip, 0 locked, N of N in left the bay again` | row 02f | `LIP95 line ...`, `LIP95:` |
| 02f | 02f_lip95_red_off | 02e again (`REACH_EDGECAPS_V68=off`) | (this is the red) `LIP95: FAIL`, now with its lip stops counted (the PC's 02e printed 8) | | same |

**Expected on the PC (guessed from the PC's 01e/02e lines, same physics):**
- 01f: **FAIL, 2 lip stops** (x -0.75 and -0.65, both at hull (-0.78, 1.77, -8.25)). Each now gets a side step. 18 of 18 in leave the bay (8 straight out to z -14).
- 02f: FAIL with about 8 lip stops.

If 01f's two lip stops side-step free (moved >= 0.3 m), they are not traps. A body there only fails to get in on that line. See NOTES_08e.md for the next step either way.

## How to use it
1. Set `TREE` (the V68 fold tree that ran 08d) and `GODOT`.
2. `bat\00f_preflight.bat`: expect `tests/v68/unstick/fbwalk.gd` DIFF (08d's copy). Copy the 08e file over it (test file only).
3. Run 01f and 02f (or `bat\99f_run_08e.bat`, 10 min cooldown between them; `set DRYRUN=1` prints only). Each needs about 7.2 GB free RAM and takes about 6 min.
