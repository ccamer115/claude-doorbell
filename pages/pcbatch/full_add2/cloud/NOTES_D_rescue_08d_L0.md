# 08d item D: UNSTICKRESCUE r7 pin (Claude2 L0, 8 Dec 2026, about 10:20Z)

Fiction: a video game. This adds Claude2 L0's item D to the edge-caps thread's 08d (items A, B and C: see APPLY_08d.md, ROWS_08d.md). Test file only: no game script reads it, and no switch or default changes.

## File
- `tree/tests/v68/unstick/rescue_r7.gd` v3, sha256 starting `8dd04f437790bdbe` (CRLF, like before). It replaces the 08c v2 (`5f03cd69`), which the PC has now.

## Why 08c's v2 stayed VOID
- v2 set the player 25 mm down into the floor, but the depth is read after 3 settle frames.
- In those frames the body's own move_and_slide lifts a capsule out of a flat floor. So the PC read 0.003 / 0.000 m, byte for byte the same as Rim OFF.
- A floor overlap is not a pin.

## What v3 does
- HUNT-A1's real pin was the capsule about 3 cm inside a solid block's corner: free to +x/+z, solid to -x/-z (see the `fps/v61/veh/unstick.gd` header). move_and_slide does not always recover from that.
- v3 pushes each recorded spot sideways into the solid next to it. It tries 8 headings in 5 mm steps out to 8 cm, measuring the depth at once (no physics frame), and keeps the heading that reaches PUSH_TO = 25 mm soonest (Claude1: at least 20 mm).
- New lines:
  - `UNSTICKRESCUE R7 <A|B> place: recorded spot X m deep; pushed Y m toward heading H deg (x+ = 0, z+ = 90): Z m deep at <pos>`. If no heading reaches 25 mm within 8 cm it says so, and the recorded spot is used.
  - For the first heading of each arm: `UNSTICKRESCUE   <none|v61|v68> arm: depth by frame f0 -> f1 -> f2 -> f3 m, moved N m while settling`. Frame 0 is read before any physics tick, so this shows exactly where any depth is lost, as Claude1 asked.
- Unchanged: the PINNED rule (start depth > TOUCH after the settle, and the "none" arm frees at most 1 of 4 headings), the three arms, DEEP and the verdict.
- If the body still frees itself from the corner with unstick off, the row stays VOID honestly, and the place line and the by-frame lines show why. Send me those lines.

## Rows (in `bat\`; same TREE / GODOT edits; desert-free but merge02_reach, about 6 GB; `--fixed-fps 60`)
| row | bat | env | green / red |
|---|---|---|---|
| 18e | `18e_rescue_on.bat` | REACH_UNSTICK_V61=on, REACH_UNSTICKDEPTH_V68=on, REACH_DESERTRIM_V67=on | `UNSTICKRESCUE: PASS (r7 pinned n>=1, rescued by v68 n ...)` |
| 19e | `19e_rescue_red_unstickoff.bat` | REACH_UNSTICK_V61=off, REACH_UNSTICKDEPTH_V68=on, REACH_DESERTRIM_V67=on | red: `UNSTICKRESCUE: FAIL` (nothing set down) |

- They replace the 95d rows 18/19, with the same script and arguments.
- The bats set `REACH_DESERTRIM_V67=on` themselves, because the 08d `run_row.ps1` is the edge-caps thread's copy as delivered (the 95d runner without the 08:33Z Rim default line). The 08d A/B/C rows set it in their own env too.

## Checked on the laptop
- `--check-only` parse of v3: exit 0, 0 errors. Red (a broken script): Parse Error.
- The rescue rows themselves are not run on the laptop (merge02_reach needs about 6 GB; the laptop has 4.8 GB free).
