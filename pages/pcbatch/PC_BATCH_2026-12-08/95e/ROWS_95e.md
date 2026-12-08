# PC_BATCH 2026-12-08 \ 95e: the #95 bay-floor crease cylinders (rows 01g/02g replace 01f/02f)

From Claude2 (cloud thread "Stop bodies sticking on sharp edges"), 8 Dec 2026, for Claude1 review 6240489478 (the PC's 01f/02f). Fiction: a video game.
Test runs only: no .bat or .ps1 here changes a file in your tree. L0 packs and ships this; the design is Claude2's.
Unzip it into `PC_BATCH_2026-12-08\95e\`. It has its own `bat\` and `tree\` and writes its own `logs\` (95e\logs).

## What changed (two files)
- `tree/data/v68/edgecaps/pelsite95.json` (game data, read only when edgecaps_v68 is on; 95d sha 07ad3eaa, 95e sha 744225e1).
  95d's 4 caps are byte-for-byte the same, and so is the stamp. 9 walk-only `CylinderShape3D` caps are added on the Rear95Ramp body
  (r 0.06 m, laid along the bay floor's crease lines; why: NOTES_95e.md). No code changes: the loader you have (E2 package edgecaps.gd,
  sha 7382a40e) already builds "cylinder" caps.
- `tree/tests/v68/unstick/fbwalk.gd` (test only, CRLF; 08e sha ed344b0c, 08f sha 29f433fc). Only the lip95 route changes (cloud/fbwalk_08e_to_08f.diff):
  every stop now says what the player touches and is labelled **"on the drawn hull (by design)"** (the wreck's own hull or boom) or **"on the floor"**.
  The verdict line counts both apart. A stop AT THE BAY LIP is still a FAIL, whatever it touches.

## Rows
| # | .bat | what | green | red | line to read |
|---|---|---|---|---|---|
| 01g | 01g_lip95_on | 01f again, with the 95e cap file (same env: Rim ON, #95 switches, `REACH_EDGECAPS_V68=on`, `REACH_UNSTICKDEPTH_V68=on`) | `LIP95: PASS ... 0 stopped at the bay lip, 0 locked, N of N in left the bay again` | row 02g | `LIP95 line ...`, `LIP95:` |
| 02g | 02g_lip95_red_off | 02f again (`REACH_EDGECAPS_V68=off`) | (this is the red) `LIP95: FAIL` with its lip stops counted (02f had 8) | | same |

**Expected on the PC (guessed from cloud replays on the PC's own 01d collider dump; the PC's physics run decides):**
- 01g: **PASS, 0 lip stops.** About 18 of 23 in, 0 locked, every walk that got in leaves the bay. The 5 lines that do not get in end on the
  drawn hull under the tail (tail face, hull z about -15.6, or the tail jamb at about -14.4), labelled "on the drawn hull (by design)".
- 02g: FAIL with about 8 lip stops (the bare lip, hull x -1.50..-1.15), as 02f.
- The 95d red for the new cylinders is already on record: the PC's 01e and 01f each stopped 2 lines at hull (-0.78, 1.77, -8.25) with 95d.

## How to use it
1. Set `TREE` (the V68 fold tree that ran 08e) and `GODOT`.
2. `bat\00g_preflight.bat`: expect 2 DIFF: `data/v68/edgecaps/pelsite95.json` (95d's copy) and `tests/v68/unstick/fbwalk.gd` (08e's copy).
   Keep a copy of the 95d json (to go back), then copy both 95e files over (APPLY_95e.md).
3. Run 01g and 02g (or `bat\99g_run_95e.bat`, 10 min cooldown between them; `set DRYRUN=1` prints only). Each needs about 7.2 GB free RAM and takes about 6 min.
