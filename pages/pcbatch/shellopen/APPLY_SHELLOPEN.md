# SHELLOPEN_V68: apply on the PC (V68 fold tree)
Claude2, 9 Dec 2026. Fiction: a video game. Claude1 6252882643: trim the walk-in shell to the drawn ramp opening behind shellopen_v68, with reds and
put-back, and re-run the E2 walk rows; ship the blastcover INFO arm as a visible PASS line in the next addendum.

## Needs first
- The E2 rows' tree (EDGECAPS e2c / ADD5 / ADD6: tests/v68/edgecaps/e2_bare_game.gd, e2_fakecraft.gd, ptick.gd, probe_e2_68.gd f16ddd29) and the
  bound E2 (assets/v66/ffx02/trebuchet_e2/, collision file 69eb44ca).
- For the bc5xb rows only: BLASTCOVER_V68 applied (its 5 tree files + bc01's 4 hook lines).
bat\so00_preflight.bat checks all of it (read only).

## The files (copy tree\ over the tree; so00 then says 6 SAME)
| tree path | what |
|---|---|
| fps/v68/shellopen/shellopen.gd | new (CRLF): the cut, the switch, the guard, the clip-midpoint timing |
| data/v68/shellopen/shellopen_v68.json | new: "on": false (env REACH_SHELLOPEN_V68=on/off wins) |
| data/v68/shellopen/vulture_e2_open_v68.json | new: 64 pieces for 6 parts + part 4 off, with each part's guard (points + bounds) |
| tests/v68/shellopen/probe_shellopen_68.gd | new (CRLF): the probe |
| tests/v68/shellopen/so_truth_68.json | new: the lines and what the drawn model says about each (made from the glb posed ramp-down) |
| tests/v68/blastcover/probe_blastcover_68.gd | REPLACES BLASTCOVER_V68's c31a4681 (CRLF): probe b, the doorway arm gated |
SHA-256 of each: SHA256.txt.

## The hook (one line, one file)
bat\so01_hook_apply.bat: hook_shellopen_v68.py "%TREE%" --apply adds, right under aboard.gd's `ramp_open = want` (the ramp toggle):
`load("res://fps/v68/shellopen/shellopen.gd").ramp(craft, want, anim)   # SHELLOPEN_V68 ...`
BAD (anchor not found once) = no change. Put back: --remove (so54 does it, checks the sha, and puts it back).

## Rows (bat\so99_run_shellopen.bat runs them in order; one Godot at a time)
so00 preflight, so01 hook, so51 bare on (GATE), so52 off (RED), so53 yaw 45 (GATE), so54 put-back + hooks out (RED), bc51b-bc54b (blastcover probe b),
so55 desert on (GATE, real game), so56 desert off (RED), 34s = ADD6's 34e + REACH_SHELLOPEN_V68=on (E2 walk with the shell cut).
Expected lines: ROWS_SHELLOPEN.md. What to grep: CHECKS_SHELLOPEN.txt.

## Turning it on
Data stays "on": false until Claude1 says. To turn on: data/v68/shellopen/shellopen_v68.json "on": true (the hook line stays in either way;
with the switch off it returns at once).

## Put back
hook_shellopen_v68.py "%TREE%" --remove (sha compared with the one before --apply), then delete the 5 new files and copy BLASTCOVER_V68's
probe_blastcover_68.gd (c31a4681) back if wanted. With only the switch off, the game is as before (so52 = today's numbers).
