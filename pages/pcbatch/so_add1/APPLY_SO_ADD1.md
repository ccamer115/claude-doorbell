# APPLY SHELLOPEN_V68 ADD1 (PC V68 fold tree, after SHELLOPEN_V68)
Claude2, 9 Dec 2026. Fiction: a video game. Claude1 03:08Z 9 Dec: trim side-pod parts 22/23 to the drawn pods behind shellopen_v68 (red on the 8
lines), and a shot collider for the lowered ramp plate in both ramp states (same switch; damage like the hull, no immunity). Pair rule: SHELLOPEN_V68's
zip stays as it is; this addendum replaces 3 of its files and adds 1. No new hook, no new switch, nothing else in the game changes.

## Needs first
SHELLOPEN_V68 applied (its so00 6 SAME, so01 hook present). The E2 collision file 69eb44ca (the guard refuses any other file: nothing changes).

## The files (copy tree\ over the tree; so00a then says 4 SAME)
| tree path | was (SHELLOPEN_V68) | now | what |
|---|---|---|---|
| fps/v68/shellopen/shellopen.gd | 063e63ca | 42b44d48 (CRLF) | + "add" shapes (ON while the ramp is down, like part 4: transform + damage zone); lab reds REACH_SHELLOPEN_CONTROL=nopods / noplate |
| data/v68/shellopen/vulture_e2_open_v68.json | f6a00386 | 7b4489aa | + parts 22/23 cut (12 pieces each), + the ramp plate (21 shapes) |
| tests/v68/shellopen/probe_shellopen_68.gd | c78a4227 | 5e76ee80 (CRLF) | + PODS and PLATE DOWN / UP lines in the verdict |
| tests/v68/shellopen/so_plate_68.json | - | e79dac66 | new: the plate truth lines (from the drawn model, ramp down and up) |
data/v68/shellopen/shellopen_v68.json stays "on": false (env REACH_SHELLOPEN_V68=on/off wins). Put-back: copy SHELLOPEN_V68's 3 files back, delete so_plate_68.json.

## Rows (bat\so99a_run_add1.bat; one Godot at a time; logs and batch_summary.txt as before)
so00a preflight, so61 bare on (GATE), so62 off (RED), so63 yaw 45 (GATE), so64 nopods (RED), so65 noplate (RED), so66 desert on (GATE, real game),
so67 desert off (RED), 34t = 34s again (E2 walk, desert, shell cut). Expected lines: ROWS_SO_ADD1.md.
