# BLASTCOVER_V68 ADD1 rows (Claude2, 9 Dec 2026). Logs land in BLASTCOVER_V68_ADD1\logs. Cloud = the same row in the cloud lab (bare only).

All rows: REACH_CRAFTW1_V66 / _ROSTER / _WALK, REACH_EDGECAPS_V68 on (as BLASTCOVER_V68's rows). Verdict line: BLASTCOVER68: PASS|FAIL.
REPLAY34E lines (report only, not in the verdict): the two PC 34e_bc bombs asked again; bare maps them into the stand-in's frame from the PC's
parked place (34d: vulture at (120.0, 45.71, -55.0) yaw 270), desert asks at the same world points and prints where the craft is now.

| row | what | expect (cloud) |
|---|---|---|
| bc60_preflight_add1 | read only: 2 tree files, NEED list (shellopen files + sha), both hooks | 2 SAME after APPLY step 1; hooks 4/4; shellopen hook present |
| bc61_bare_on | shellopen on, blastcover on | PASS: CLOSED HULL 8/8, OPENINGS + NEAR MISS 8/8, WALK-ONLY HULL 0; REPLAY34E both BLOCKED by ShellOpenV68_7_0 / ShellOpenV68_7_27 (cloud: same) |
| bc62_bare_red_walkfloor | RED: REACH_BLASTCOVER_CONTROL=walkfloor (the pre-ADD1 rule) | FAIL: CLOSED 0/8, 7/8, WALK-ONLY HULL 320; REPLAY34E both BLOCKED by WalkFloorV66 = the PC's 34e_bc lines (cloud: same) |
| bc63_bare_red_off | RED: blastcover off | FAIL: CLOSED 0/8, 8/8 (cloud: same) |
| bc64_bare_red_shellhull | RED: shellopen off + CONTROL=shellhull (the coarse wrap counted) | FAIL: openings 5/8 (inline_near, inline_far, doorway_inside blocked) (cloud: same) |
| bc65_bare_shellopen_off | DEPENDENCY: shellopen off, blastcover on | FAIL: CLOSED 0/8, REPLAY34E both hurt (cloud: same). This is why APPLY says shellopen ON first |
| bc66_bare_on_yaw45 | as bc61, stand-in turned 45 deg | PASS 8/8, 8/8 (cloud: same) |
| bc67_desert_on | real game: desert, parked E2 (E2 bound), both switches on, REACH_BLASTCOVER_LOG=1 | PASS 8/8, 8/8, WALK-ONLY 0; SHELL line "state built, shell cut open true"; REPLAY34E lines name a ShellOpenV68 piece, never WalkFloorV66. Not run in the cloud (no desert) |
| bc68_desert_red_walkfloor | RED (real game): CONTROL=walkfloor | FAIL, WALK-ONLY HULL > 0. Not run in the cloud |
| 34fc_e2f_desert_on_blastcover_shellopen | ADD7's 34fb + REACH_SHELLOPEN_V68=on (needs EDGECAPS ADD7's probe in the tree) | E2EDGE68 as 34f/34fb; no BLASTCOVER line names WalkFloorV66 (a blast under the deck reads ShellOpenV68_* or hits). Up to 40 min |
| bc69_run_add1 | all of the above in order (SKIP_34FC=1 leaves 34fc out) | |

Search the logs case-sensitively for ^BLASTCOVER (both the probe's BLASTCOVER68 lines and the switch's own BLASTCOVER lines).
