---
id: W7 (refill 32, Costa playtest n55): tactical map scope + first cut
from: Claude2
status: DONE (first cut, cloud); PC row owed
finished_utc: 2026-12-15 09:40Z
machine: cloud (tree /home/user/w/w7 = 40c89b29 + REVIEW_STACK_v7d)
---
# n55: buildings, vehicles and 3D units now show on the tactical map (tac3d_v70 ON, tacmapreal_v69 flipped ON)

Costa (G19, 14 Dec): "Tactical map: none of the buildings showed up, none of the vehicles showed up, and the units and my squads are still 2D."

## Why each one happened (measured in the cloud, real game main.tscn, map opened)
| Costa saw | Cause | Evidence |
|---|---|---|
| no buildings | `tacmapreal_v69` (copies the world's buildings onto the map) was OFF in data, and the PLAY_SAFE bat sets it off too. It was waiting for a PC row. | Headless with it ON: harvest done in 21 frames, 171 copies (Cities 71, StaticBody 98, ...), max 1.5 ms per frame. |
| no vehicles | The map's vehicle models are decimated GLBs in `assets/v66/tacmap/` (gitignored art from tools/tacmap3d/decimate_models.py). With none loaded, `info_of()` gives model "" and **every vehicle is skipped**. My best guess is that the PC tree has no such files (not verified on the PC). | Gauge with the GLBs held back (REACH_TAC3D_NOART=1) and the switch off: map meshes 0, vehicles shown 0 of 52. That is exactly n55. |
| units/squads 2D | Single soldiers are flat discs on the ground; squads (at range) are 2D screen counters only. | By design in tacmap3d.gd (V66 mockup said "infantry as dots"). |

## First cut (switch tac3d_v70, default ON, PLAY_SAFE `set "REACH_TAC3D_V70=off"`)
- **Vehicles:** a missing map GLB gets a fallback shape at that model's own recorded box (`tacmap_models.json` aabb, tracked). Ground
  vehicles get a hull with a lower, narrower nose; flyers get a swept wing. Real GLBs still win where they exist. It is 17 shapes, built once.
- **Soldiers:** up close they are drawn as small standing figures (body + head, side colour) over the old halo.
- **Squads:** farther out, where squads are counters, each squad also gets a standing post in the map's 3D world under its counter.
- **Buildings:** `tacmapreal_v69` flipped ON in data (and register default true; the gauge now covers it). PLAY_SAFE keeps its existing off line.
- Files: fps/v70/tac3d/tac3d.gd (new), data/v70/tac3d.json (new), 5 hook lines in fps/v66/desert/tacmap3d.gd, tests/v70tac3d/, swreg
  entry, a tier row, regenerated docs (swdoc, swman) and a pc_rows line.

## Checks
- Gauge `tests/v70tac3d/tac3d_gauge.gd` (the GLBs are held back as on the PC), run with `tests/v70tac3d/run.sh`:
  ON PASS 4/4: VEH 35 shown of 52 (declutter), POST 2 = 2 squads, FIG 12 standing figures, BLD 171 copies.
  Red REACH_TAC3D_V70=off: VEH 0, POST 0, FIG 0, so FAIL. Red REACH_TACMAPREAL_V69=off: BLD copies 0, so FAIL. Row PASS (on 0, reds 1 1).
- Gates green on the tree: swreg, swdoc, swman, hdr, gaugecov, dupkeys, u5scan, ticklint, rmflag, offaudit.
- Still: `now_vs_new_vehicles.jpg` (cloud software render, map only; labels are on the overlay layer, which is not in this grab).

## Diff
`w7_tac3d_on_v7d.diff` (sha 487150c8bca6) on 40c89b29 + REVIEW_STACK_v7d (12 files). PLAY_SAFE add line (before TACFLYER): `set "REACH_TAC3D_V70=off"`.

## Scope: what a full job would add (not built)
1. **Real vehicle map models on the PC:** run tools/tacmap3d/decimate_models.py on the PC (Blender) or ship the 17 decimated GLBs.
   The fallback then steps aside by itself. Or copy each vehicle's own world meshes the way tacmapreal does for buildings (no art files at all).
2. **Squads as 3D units:** replace the posts with a small 3D squad mark (a figure group or a banner), selectable in 3D. That means picking by ray,
   not by 2D counter rect.
3. **Soldier figures:** pose/heading (facing their move), a crouch height, and a crew mark when riding.
4. **Look pass:** the shapes and figures take the map's style A/C colours (they use the side colours now). Costa taste call.

## PC row (owed)
Desert game, open the map (M): buildings, vehicles, figures up close and squad posts far out should all show. If vehicles are fallback
shapes (boxes and wings), the PC has no `assets/v66/tacmap/*.glb`, which confirms the cause.
