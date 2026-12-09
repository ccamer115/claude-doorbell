# APPLY SHELLOPEN_V68 ADD2 (PC V68 fold tree, after SHELLOPEN_V68 and ADD1)
Claude2, 9 Dec 2026. Fiction: a video game. Claude1 04:12Z + 05:04Z 9 Dec (pod trim permanent in both ramp states; trim the remaining open air:
pods / strip / gear well, part 8's 1.87 m stop, part 7's 1.13 m stop, part 7 piece 27 = the cockpit stair; a red per region; NEW HOLES 0) and
07:17Z ("A, ship ADD2 now with those gates and reds"). Pair rule: SHELLOPEN_V68's and ADD1's zips stay as they are; this addendum replaces 3 of
ADD1's files, adds 1, and adds ONE hook line (aboard.gd setup()). Same switch shellopen_v68 (data stays "on": false; env REACH_SHELLOPEN_V68 wins).

## Needs first
SHELLOPEN_V68 applied (so00 6 SAME, so01 hook present) and ADD1 copied (so00a 4 SAME). The E2 collision file 69eb44ca (the guard refuses any
other file: nothing changes). OneDrive layout: this folder sits in deliverables\SHELLOPEN_V68\ADD2\ (the hook tool reads SHELLOPEN_V68's own
put-back file from ..\..\bat\ to know aboard.gd's sha before any shellopen line).

## 1. The files (copy tree\ over the tree; so00b then says 4 SAME)
| tree path | was (ADD1) | now | what |
|---|---|---|---|
| fps/v68/shellopen/shellopen.gd | 42b44d48 | 59201677 (CRLF) | + ensure(craft) at set-up; "always" pieces (parts 22/23 cut, both ramp states); "replace_up" pieces (parts 7/8 notched under the shut ramp, ramp up only); lab reds from the data file's "lab" list |
| data/v68/shellopen/vulture_e2_open_v68.json | 7b4489aa | de6749b3 | part 7 = 190 pieces (was 29), part 8 = 7, parts 10/11 = 10, 14/15 = 4; always 22 = 64, 23 = 69; replace_up 7 = 4, 8 = 4; plate 21 as ADD1 |
| tests/v68/shellopen/probe_shellopen_68.gd | 5e76ee80 | 5b3ffe28 (CRLF) | + set-up gate, TODAY baseline in the same run, REGIONS (22 regions, both states), NEW HOLES vs TODAY, PODS in both ramp states, ray cost (report) |
| tests/v68/shellopen/so_regions_68.json | - | e1209d84 | new: 3,670 truth lines through open air (from the drawn model), gate per region |

## 2. The hook line (bat\so01b_hook_apply_add2.bat)
hook_shellopen_v68.py v2 adds line 2 under aboard.gd's `load("res://fps/v66/vulghost/vulengines.gd").ensure(c)` (set-up), keeps line 1
(SHELLOPEN_V68's, under `ramp_open = want`). BAD = no change. Keeps line endings. Cloud lab: aboard.gd 72327f37 (no line) -> 62602d52 (both).

## 3. Rows (bat\so99b_run_add2.bat; one Godot at a time; logs and batch_summary.txt as before)
so00b preflight, so01b hook, so71 bare on (GATE), so72 off (RED), so73 yaw 45 (GATE), reds so74 nopods, so75 add1pods, so76 noup, so77 oldhinge,
so78 oldp7, so79 nosetup, so65b noplate, so80 hooks out (put-back + RED, puts the lines back), so81 desert on (GATE), so82 desert off (RED),
34v E2 walk (34s with ADD2). Expected lines: ROWS_SO_ADD2.md.

## Put-back
`python -I bat\hook_shellopen_v68.py "%TREE%" --remove` (both lines out; sha compared with the file before any shellopen line), copy ADD1's 3
files back, delete tests/v68/shellopen/so_regions_68.json. Or switch off: REACH_SHELLOPEN_V68=off (set-up and the ramp build nothing).
