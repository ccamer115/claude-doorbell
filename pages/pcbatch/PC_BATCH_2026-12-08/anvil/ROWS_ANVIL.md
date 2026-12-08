# PC_BATCH 2026-12-08 \ anvil: EDGECAPS_V68 Anvil rows (stair ramps + rounded edges)

From Claude2 (cloud thread "Stop bodies sticking on sharp edges"), 8 Dec 2026. Fiction: a video game. Test runs only: no .bat or .ps1 here changes a file in your tree.
Unzip this into `PC_BATCH_2026-12-08\anvil\`. It has its own `bat\`, `tree\`, `patches\` and writes its own `logs\` (anvil\logs).

## Before the rows
1. **Fold 95d first** (or at least its `fps/v61/veh/unstick.gd`). The rows set `REACH_UNSTICKDEPTH_V68=on`. Without 95d's unstick the env does nothing, and the V61 test reads a touch at a ramp foot as "inside": 8 one-tick pinches in the cloud climb, 0 set-downs.
2. Set `TREE` and `GODOT` (top of each .bat, or `set` them first).
3. Copy `tree\` into TREE: `fps/v68/edgecaps/edgecaps.gd` (CHANGED vs 95: piece caps + layers), `data/v68/edgecaps/anvil_v68.json` (NEW), `tests/v68/edgecaps/probe_anvil68.gd` (NEW), `tools/patch_anvil_edgecaps68.py` (NEW).
4. Hook the Anvil: `python "%TREE%\tools\patch_anvil_edgecaps68.py" "%TREE%" --apply` (`--check` first if you like: it should say `OK: 4 anchors found once each`). It adds 5 lines tagged `# EDGECAPS_V68 anvil` to `fps/v66/desert/anvil_layout.gd`, keeps CRLF and writes a `.pre_edgecaps68` backup. `--remove` takes them out byte-exact.
5. Run `bat\00a_preflight.bat`. Expect SAME for the 4 tree files and the hook check to say `already patched: 5 tagged lines`.
6. Run the rows one at a time, or `bat\99a_run_anvil.bat` (10 min cooldown between rows; `set DRYRUN=1` prints only).

## Rows
All three rows are windowed 1280x720 desert rows. The probe applies the TESTS menu row `v66_desert_play_medium` env under the row env. They need about 7.2 GB of free RAM. Timeout 900 s.
Firebase Anvil env in all three: `REACH_ANVIL_SURVONLY=off`, `REACH_ANVIL_LAYOUT_V66=on`, `REACH_ANVILCOLL_V66=on`, `REACH_UNSTICK_V61=on`, `REACH_UNSTICKDEPTH_V68=on`.

| # | .bat | what | env on top of the Anvil env | expected (green) | red / control | log line to read |
|---|---|---|---|---|---|---|
| 22 | 22_anvil68_on | Caps on, box collision. The real player walks up and down every ramped flight (standing and crouched), walks into every capped lock pose, and counts unstick set-downs | `REACH_ANVILCOLLMERGE_V67=off`, `REACH_EDGECAPS_V68=on` | `ANVIL68: PASS (edgecaps_v68 on) CAPS 1618/1618, STAIRS up 14 of 14 down 14 of 14, LOCKS 0 of 30, unstick set-downs 0` | row 23 | `ANVIL68:` (and `ANVIL68 STAIR`, `ANVIL68 LOCK` lines for detail) |
| 23 | 23_anvil68_red_off | 22's red: caps off | `REACH_ANVILCOLLMERGE_V67=off`, `REACH_EDGECAPS_V68=off` | (this is the red) | `ANVIL68: FAIL (edgecaps_v68 off) CAPS 0/1618, STAIRS up 0 of 14 ...`; LOCKS above 0 expected | same as 22 |
| 24 | 24_anvil68_merged_on | Caps on with the V67 merged wall chunks (anvilcollmerge_v67), the other collision arm | `REACH_ANVILCOLLMERGE_V67=on`, `REACH_EDGECAPS_V68=on` | the same PASS line as 22 | row 23 | same as 22 |

`ANVIL68: FAIL setup` means the hook is missing (step 4 not run). `ANVIL68: FAIL watchdog` means 900 s passed.

## What to expect in the red (row 23)
- **Measured in the cloud (stub game, the real anvil_layout.gd + edgecaps.gd + unstick.gd):** `CAPS 0/1618, STAIRS up 0 of 14 down 0 of 14, LOCKS 2 of 30, unstick set-downs 13`. DOWN is only tried after UP reaches the top, so it reads 0 too.
- **Guessed for the game:** the LOCKS count. Contact order in the full game differs from the stub, so 1-10 locked poses is the guess. CAPS 0 and STAIRS up 0 hold regardless, so the red FAILs on those alone.

## Measured in the cloud (the Anvil's own collision, built by the real anvil_layout.gd code path from the art json)
| check | caps off (the red) | caps on |
|---|---|---|
| Stair climb, real player tick, 16 flights (anvil_climb.gd) | up 0 of 16, down 15 of 16 | up 14 of 16, down 15 of 16 (the 2 misses: the air pad crew treads, no floor at their foot) |
| Box arm sweep + lockwalk confirm (edge_sweep + lockwalk) | 762 marks, 59 poses | 276 marks, 1 pose (a placement artifact, see NOTES) |
| Box arm walk-in locks (walk into each of the 59 poses) | 8 | 0 |
| Merged arm sweep + lockwalk confirm | 270 marks, 35 poses | 228 marks, 0 poses |
| Merged arm walk-in locks (the 35 poses) | 7 | 0 |
| Caps moved 100 m away (same shape count; control for contact order) | 756 marks, 55 poses; walk-in 8 | (control) |
| Stub probe (probe_anvil68.gd) | FAIL, as above | PASS box arm and merged arm |
