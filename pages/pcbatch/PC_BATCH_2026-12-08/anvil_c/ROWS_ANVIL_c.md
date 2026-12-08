# PC_BATCH 2026-12-08 \ anvil_c: EDGECAPS_V68 ANVIL_c rows (corner walk-ups onto the walkways; replaces the anvil_b rows 25-27)

From Claude2 (cloud thread "Stop bodies sticking on sharp edges"), 8 Dec 2026. Fiction: a video game. Test runs only: no .bat or .ps1 here changes a file in your tree.
Unzip this into `PC_BATCH_2026-12-08\anvil_c\`. It has its own `bat\`, `tree\`, `patches\` and writes its own `logs\` (anvil_c\logs).

## Before the rows
1. **Fold 95d first** (or at least its `fps/v61/veh/unstick.gd`). The rows set `REACH_UNSTICKDEPTH_V68=on`.
2. Set `TREE` and `GODOT` (top of each .bat, or `set` them first).
3. Fold per APPLY_EDGECAPS_ANVIL_c.md: copy `tree\` into TREE, and run the hook patcher if neither ANVIL nor ANVIL_b is folded yet.
4. Run `bat\00a_preflight.bat`. Expect SAME for the 4 tree files, and the hook check to say `already patched: 5 tagged lines`.
5. Run the rows one at a time, or `bat\99a_run_anvil_c.bat` (10 min cooldown between rows; `set DRYRUN=1` prints only).

## Rows
All three rows are windowed 1280x720 desert rows. The probe applies the TESTS menu row `v66_desert_play_medium` env under the row env. They need about 7.2 GB of free RAM. **Timeout 1500 s** (the probe walks about 420 s of game time with caps on, 565 s off, in the cloud stub; plus the load).
Firebase Anvil env in all three: `REACH_ANVIL_SURVONLY=off`, `REACH_ANVIL_LAYOUT_V66=on`, `REACH_ANVILCOLL_V66=on`, `REACH_UNSTICK_V61=on`, `REACH_UNSTICKDEPTH_V68=on`.

| # | .bat | what | env on top of the Anvil env | expected (green) | red / control | log line to read |
|---|---|---|---|---|---|---|
| 28 | 28_anvilc_on | Caps on, box collision. The real player walks every ramped flight, the first firing step's walk-ups (up, down, past), **5 corner walk-ups (firing step 0 both ends; 21, 23, 24 at -x): up onto the walkway, back down, and the straight graze past the walkway's outer rail end**, walks into every lock pose, and counts unstick set-downs | `REACH_ANVILCOLLMERGE_V67=off`, `REACH_EDGECAPS_V68=on` | `ANVIL68: PASS (edgecaps_v68 on) CAPS 532/532, STAIRS up 14 of 14 down 14 of 14, DECK up+down 10 of 10, ALONG 6 of 6, CORNER landing 5 of 5 up+down 10 of 10 graze LOCKED 0 of 10, LOCKS 0 of 31, unstick set-downs 0` | row 29 | `ANVIL68:` (and `ANVIL68 STAIR`, `DECK`, `ALONG`, `CORNER`, `LOCK` lines for detail) |
| 29 | 29_anvilc_red_off | 28's red: caps off | `REACH_ANVILCOLLMERGE_V67=off`, `REACH_EDGECAPS_V68=off` | (this is the red) | `ANVIL68: FAIL (edgecaps_v68 off) CAPS 0/532, STAIRS up 0 of 14 ..., DECK up+down 0 of 10, ..., CORNER landing 5 of 5 up+down 0 of 10 ...`; LOCKS above 0 expected | same as 28 |
| 30 | 30_anvilc_merged_on | Caps on with the V67 merged wall chunks (anvilcollmerge_v67), the other collision arm | `REACH_ANVILCOLLMERGE_V67=on`, `REACH_EDGECAPS_V68=on` | the same PASS line as 28 | row 29 | same as 28 |

`ANVIL68: FAIL setup` means the hook is missing. `ANVIL68: FAIL watchdog` means 1500 s passed. `CAPS 0/532` with the switch on means a stamp file differs (the warning names it; check anvil_layout.json's sha, APPLY).

## What to expect in the red (row 29)
- **Measured in the cloud** (stub game: the real anvil_layout.gd + hook + edgecaps.gd + unstick.gd): `CAPS 0/532, STAIRS up 0 of 14 down 0 of 14, DECK up+down 0 of 10, ALONG 6 of 6, CORNER landing 5 of 5 up+down 0 of 10 graze LOCKED 0 of 10, LOCKS 3 of 31, unstick set-downs 8`. One of the 3 locks is the new post's pose (RAIL_0's outer end: 7 of 8 dead with caps off, 1 of 8 with caps on). LANDING passes with caps off: it checks the art's walkway landing, which is there either way.
- **Guessed for the game:** the LOCKS count and whether a GRAZE locks (contact order in the full game differs from the stub; the cloud saw the graze lock at 1-2 of 47 corners per run). CAPS 0, STAIRS up 0, DECK 0 and CORNER up 0 hold regardless, so the red FAILs on those alone.

## Measured in the cloud (the Anvil's own collision, built by the anvil_layout.gd code path from the art json)
| check | caps off (the red) | ANVIL_b caps | ANVIL_c caps |
|---|---|---|---|
| Corner walks, 47 ends x standing/crouched = 94, real unstick | up 0 of 94 | up 0 of 94 | up 94 of 94, down 94 of 94, set-downs 0, box and merged |
| Graze past the walkway's outer rail end, 94 | LOCKED 1 | LOCKED 2 | LOCKED 0 (box and merged); without the posts 1 |
| Firing-step walk-ups, 250 runs | up 0 of 250 | up 250, down 250 | up 250, down 250 (box and merged) |
| Walk past the walk-ups on the ground (fair starts) | 406 of 406 | 406 box / 402 merged | 404 box / 406 merged; the 2 box stops are under the next walkway's deck at the ring corner, 0-1 of 8 directions dead (CHECKS 3) |
| Gap check (box arm) | | 0 | 0 |
| Walk-in locks, the 59 / 35 caps-off poses | 8 box / 7 merged (ANVIL run) | 0 / 0 | 0 / 0 |
| Stair climb, 16 runs | up 0 of 16 | up 14, down 15 | up 14, down 15 (the crew treads) |
| Caps-on edge sweep + lockwalk + walk-in | | see CHECKS.txt | see CHECKS.txt |
| Stub probe (probe_anvil68.gd) | FAIL, as above | | PASS box arm and merged arm |
