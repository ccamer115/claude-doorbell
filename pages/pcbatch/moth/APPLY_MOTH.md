# MOTH_V68: apply (Claude2, 9 Dec 2026)

Fiction: a video game. The Banshee is called the Moth on screen (ids stay `banshee` / `space_banshee`). Old in-game model, no model work.

## What changes in the tree

| file | MOTH_IN master sha | MOTH sha | change |
|---|---|---|---|
| fps/v66/bfflight/jetstall.gd | 2f102db9 | faa3043c | two new switches read here: `jetstall_onegee_v68` (sink only from the share of gravity the path does not already take) and `jetstall_craftstall_v68` (a per-craft stall speed from data). LF line endings, as the master. |
| data/v66/bfflight.json | 6669155e | 35ec0d77 | flags `jetstall_nodouble_v68`, `jetstall_onegee_v68`, `jetstall_craftstall_v68` = true; `values.jetstall.stall_mps_by_craft` = banshee 44, space_banshee 44. `jetstall_v66` stays false in data (the desert row turns it on). |
| data/v68/nohandover.json | dd1ea3e4 | bbe5ee44 | `banshee_nohandover_v68` = true (no automatic hand-over to FLIGHT; only Z changes the mode). `jets_nohandover_v68` stays false. |
| data/v66/names/names_v1.json | 81b28da8 | 92ecd251 | one rule: `Space_Banshee` -> `Space Moth` (+ a `_moth_v68` note). `names_v1` was already ON in data. |

New test files (change nothing in play): tests/v68moth/gauge_moth.gd, flylab_game.gd (cloud lab), probe_moth_names.gd, names_gap.gd + names_items.json (the rename audit).
`jetstall_nodouble_v68` itself (fix A) was already in the master code from 7 Dec; MOTH only turns it on in data.

## Steps

1. `bat\mo00_preflight.bat`: read only. Before applying: the 4 game files say MASTER, the tree files DIFF/MISSING. If any says OTHER, stop and ask (someone changed it since MOTH_IN).
2. `bat\mo90_apply.bat` (or copy `tree\` over the tree by hand). It refuses if a game file is OTHER; every copy is sha-checked.
3. `bat\mo00_preflight.bat` again: all SAME, the 4 game files MOTH.
4. `bat\mo19_run_all.bat` (rows in ROWS_MOTH.md). One Godot at a time. `DRYRUN=1` prints the command lines only.

## Put back

`bat\mo91_putback.bat` copies the 4 MOTH_IN master files back (sha-checked). Or per switch, by env, without touching files:
`REACH_BANSHEE_NOHANDOVER_V68=off`, `REACH_JETSTALL_NODOUBLE_V68=off`, `REACH_JETSTALL_ONEGEE_V68=off`, `REACH_JETSTALL_CRAFTSTALL_V68=off`, `REACH_NAMES_V1=off`.

## Needs

The rows use the desert play row's env (`v66_desert_play_medium`, applied by the gauge itself) plus `REACH_DESERTRIM_V67=on` (demo ground rule). No other package needed. Not tied to SHELLOPEN / BLASTCOVER / EDGECAPS.


## MOTH_V68b (Claude 1, 9 Dec 2026)

Only the three PowerShell helpers changed (preflight_mo.ps1, apply_mo.ps1, names_putback_row.ps1): their hash helper was named `H`, which PowerShell's built-in alias `h` (Get-History) overrides, so every hash call failed with a type-conversion error and preflight read 0 MASTER. Renamed to `Get-Sha256Lc`, with -LiteralPath. Tested with pwsh 7.4 on a fake tree: preflight 4 MASTER, apply 9 of 9, preflight 4 MOTH, putback refuses an OTHER file. Game files and rows are unchanged.

## MOTH_V68c (Claude 1, 9 Dec 2026): test-setup fixes after the PC's V68b run, plus one game fix

The V68b run applied cleanly but every flight, dive and names row failed for setup reasons:
- **Paused game.** demo.gd pauses itself when the window loses focus (unattended runs) and the desert loads behind the Esc menu. New `tests/v68moth/pause_guard.gd` resumes the game every frame it finds it paused (close_menu(), then set_paused(false), as engdmg2 driver v2.2; no Esc taps) and logs each resume (`... pause guard: ...`). Used by gauge_moth.gd and the new `tests/v68moth/gauge_dive_moth.gd`.
- **One seat per run.** gauge_moth.gd: if release() leaves the seat, the body is put back on foot (setup, logged). probe_moth_names.gd: release() after a refused exit, so the second Moth seats.
- **JSDIVE.** mo10/mo11 now run `tests/v68moth/gauge_dive_moth.gd`: the 7 Dec master gauge unchanged, plus the guard and FLIGHT mode for a dropmode craft before each window (with nohandover on the Moth stays in HOVER until Z, so jetstall did not apply).
- **Game fix (names leak, real):** the Esc menu's review-start list (fps/ui/hud.gd) showed raw ids `banshee` / `space_banshee`. With names on it now draws them through names (Moth, Space Moth; other ids get their player names too). hud.gd master sha a4387b31 -> 8796cecc; it is now the 5th game file (MASTER/MOTH/OTHER check and put-back cover it).

Preflight before apply: 5 MASTER. After: 5 MOTH. Rows as before (ROWS_MOTH.md).
