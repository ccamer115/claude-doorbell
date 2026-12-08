# APPLY EDGECAPS_V68 #95d: the 95c caps + unstickdepth_v68 (unstick no longer sets a player down for leaning on a wall)

Claude1 review 6234405703 (04:38Z 8 Dec): option A approved: "an unstick that fires on plain wall contact is a bug in itself". Fiction: a video game.
95d = the 95c caps unchanged + one fix in fps/v61/veh/unstick.gd behind its own switch `unstickdepth_v68`.

## Files (this folder = PC_BATCH_2026-12-08\95d\)
| file | change |
|---|---|
| tree/fps/v61/veh/unstick.gd | CHANGED (CRLF kept). V68 UNSTICKDEPTH: when the stuck test finds the capsule overlapping, it tries again with the capsule shrunk by TOUCH = 5 mm (radius - 5 mm, height - 10 mm). If that copy is clear, the stop was only a touch: no set-down (sensor `touch_skips`). A deeper overlap goes on to the ring search exactly as V61. `depth_on()` = flag `unstickdepth_v68` and not `depth_control_off` (a gauge control, as `control_off`). Diff: patches/fps__v61__veh__unstick.gd.diff (21 added lines, 0 removed). |
| tree/tests/v68/unstick/rescue_r7.gd | NEW, test only: r7 rescue replay + vehicle-on-player, 3 arms in one run |
| tree/tests/v68/unstick/fbwalk.gd | NEW, test only: 2-min Firebase walk (and `--route=rear95` standing walks) counting set-downs |
| tree/data/v68/edgecaps/pelsite95.json | unchanged 95c caps (sha 07ad3eaa37ddcff0), sent again for the preflight |
| data/v61/veh.json | one key `"unstickdepth_v68": true` in "flags" (patches/data__v61__veh.json.txt), when the rows pass |

## Fold steps
1. Copy `tree/fps/v61/veh/unstick.gd` over the master's. It is the laptop master's file + the diff; nothing else in it changed.
   The master copy it was made from: sha256 of the LF text 412d49f4d979bb39... (same as ProjectReach-Source's).
2. Copy `tree/tests/v68/unstick/` (test only).
3. The 95c caps: nothing to do if 95c is folded (same pelsite95.json). If not, fold 95c per EDGECAPS_V68_95c/APPLY_EDGECAPS95c.md.
4. Run the PC rows (ROWS_95d.md): 01d, 02d, 16-21.
5. When 16, 18 and 20 pass and 17, 19 and 21 show their red, add `"unstickdepth_v68": true` to data/v61/veh.json flags (switch ON in the cut).

FOLD_LOG line (suggested): `unstickdepth_v68 ON (EDGECAPS_V68 95d): unstick_v61 ignores touches <= 5 mm (no 5 cm set-down for leaning on a wall); red REACH_UNSTICKDEPTH_V68=off; rows 16-21.`

## Nothing else changes
- edgecaps.gd, pelsite.gd, the controller: no line.
- The controller still calls `UnstickV61.tick(...)` at line 146 as before.
- With the switch off the file runs exactly as V61.
