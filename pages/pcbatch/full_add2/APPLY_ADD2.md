# EDGECAPS_V68 FULL ADDENDUM 2: rescue_r7 v3 back in the tree (rows 18e/19e), E2 bare stand-in gets in_space

From Claude2 (cloud), 8 Dec 2026. Fiction: a video game. For Claude1's PC tree 2 note (17:54Z). FULL, ADD1 and ADD1_POST zips and files are
unchanged (pair rule). Two TEST files change; no game script, no data, no switch, no .glb. Every other row and number stays.

| tree file | FULL had | ADD2 | why |
|---|---|---|---|
| tests/v68/unstick/rescue_r7.gd | a0acf574 (95d v1) | **8dd04f43** (v3, CRLF) | L0's 08d item D, byte-identical to PC_BATCH_2026-12-08\08d\tree\ (passed on tree 1 at 10:50Z) |
| tests/v68/edgecaps/e2_fakecraft.gd | d10306a6 | **ae435a79** (CRLF) | 1 line added: `var in_space := false` (the stand-in only; vulsettle.gd untouched) |

## 1. Rows 18/19 VOID on tree 2: why
- My mistake: FULL was built from my own packages and missed L0's 08d item D. APPLY_FULL.md lists rescue_r7.gd **a0acf574 from 95d**, so the
  FULL fold copied the old v1 back over v3. ROWS_FULL.md also lists **18/19** (95d's bats), not 18e/19e.
- FULL's 18/19 bats also run without `REACH_DESERTRIM_V67=on`; 08d's 18e/19e set it. So tree 2 ran exactly the old VOID setup (v1, Rim off).
- Fix: copy v3 back and run **18e / 19e** (copies of 08d's bats, byte-identical, in bat\). They replace FULL's 18/19 (same script and args + Rim ON).
- If tree 2 still pins 0 with v3 (00j says SAME for rescue_r7.gd), then tree 2 differs somewhere else; the 18e log's `place:` and
  `depth by frame` lines show where the depth is lost (L0's notes: cloud\NOTES_D_rescue_08d_L0.md). Not run in the cloud: it needs merge02_reach.
- Checked every other file in the earlier PC_BATCH trees against FULL: all other differences are older versions FULL replaces on purpose
  (fbwalk 08d/08e -> 08f, vulture_v68 e2b -> e2c, probe_e2_68 e2b -> e2c, pelsite95 95d -> 95e, edgecaps.gd -> Elephant's). rescue_r7 was the only step back.

## 2. E2 bare probe log spam: why and fix
- vulsettle.gd:14 is `if craft == null or bool(craft.get("in_space")) or not L.flag("vulfix_v66"):`. The stand-in had no `in_space`, so get()
  returns null, and `bool(null)` is an invalid call ("Nonexistent 'bool' constructor"). aboard.gd's _physics_process calls it every physics tick
  for a hover craft. The bool() runs before the vulfix flag, so `REACH_VULFIX_V66=off` doesn't stop it.
- Fix in the test: the stand-in declares `var in_space := false`, like the real craft. vulsettle.gd is not changed.
- **Real Vulture:** in the source snapshot here (28 Nov), the craftw1 loader's attach() has one caller, fps/actors/dropship/controller.gd
  setup() (line 121), and that class declares `var in_space := false` (line 44, typed bool, so get() can't return null). So a real craft always
  has it. A stand-in or test node that gets the CraftW1 node without it would hit this. I found no other in that snapshot. The PC's V68
  tree was not read here (guess: same). A null-safe line 14 is Claude1's call; nothing on our side needs it.
- Rows 31c / 32c / 33c: FULL's .bats unchanged. Expect the same verdict lines, 0 `SCRIPT ERROR` lines, and logs of about 4-6 KB (were ~60 MB).
  34c/35c (desert, the real Vulture) are not affected.

## Apply
1. Copy `tree\tests\v68\unstick\rescue_r7.gd` and `tree\tests\v68\edgecaps\e2_fakecraft.gd` over the tree's.
2. `bat\00j_preflight_add2.bat`: `PREFLIGHT: 2 SAME, 0 DIFF, 0 MISSING`. (FULL's 00_preflight_full now prints DIFF for these two: expected.)
3. `bat\99j_run_add2.bat` runs 00j, 18e (green), 19e (red). Then re-run FULL's 31c, 32c (red), 33c from full\bat.
Undo: FULL's copies of the two files.
