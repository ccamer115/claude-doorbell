---
id: X2 rockvar held OFF on e7219965 (refill 8 / COORD_PC_FIXES 2a)
from: Claude2
status: DONE
finished_utc: 2026-12-14T20:45Z
machine: cloud
weekly_usage: unknown (threads cannot read Settings > Usage)
laptop_health: na (cloud only)
---
# rockvar ON: the PC's RV-MATCH fail was a gauge bug; gauge fixed (scale + point-by-point geometry), ftkkit trimesh hardened, data ON
## Diagnosis (measured, cloud e7219965)
- Reproduced the PC numbers: with ftkkit ON, 487 of 506 bodies "differ" (PC 492/511); with ftkkit off, 0 (PC 5, see below).
- Cause: FTK pieces keep their fit scale (ftk_s) x the rockvar scale INSIDE the shape points (ftkkit.shapes). The old RV-MATCH read the scale
  from cs.scale (= 1) and the source node from the DFB glb path, so every FTK body read as wrong while the rock and its body coincided.
- Real latent bug found while checking: trimesh bodies ignored the kit LOD0 node's own transform, which the drawn rock uses. It is identity
  in today's kit (ftkkit says "the kit has none"), so nothing changes in play. But on a test kit with a node offset the body sat 1.94 m beside the rock. Fixed.
- Trap: headless Godot returns identity MultiMesh instance transforms, so this gauge needs a real renderer (xvfb + opengl3 in the cloud, any window on the PC).
## Change (X2_rockvar_on_e7219965.diff, sha256 83b3ae3a..., 4 files, applies clean on e7219965)
- tests/v70rockvar/rockvar_gauge.gd: RV-MATCH uses each row's real scale and source node (FTK kit LOD0 for ftk rows). It adds a geometry check: the body's
  trimesh faces in the world vs the drawn LOD0 faces through the drawn instance (5 mm). It skips rockfar far twins.
- fps/v70/ftkkit/ftkkit.gd: trimesh faces x the LOD0 node transform (identity today = same bodies). Gauge red REACH_FTKKIT_CONTROL=nosrcxf.
- data/v70/rockvar.json flag ON (comment says why); swreg default true.
- PLAY_SAFE: REACH_ROCKVAR_V70=off (the line rockvar always had; add it if the PC bat lacks it, it is not in PLAY_SAFE_cdd5b0f4_full.bat).
## Checks (logs/, cloud, stand-in FTK kit with the real piece names and sizes, xvfb opengl3)
- data default (no env): ROCKVAR PASS. ON + ftkkit ON: RV-MATCH PASS 506 bodies (487 FTK), 0 off, worst 1.9 mm. ftkkit off: PASS.
- red REACH_ROCKVAR_V70=off: RV-VARY + RV-TWIN FAIL (rc 1).
- red REACH_FTKKIT_CONTROL=shift: RV-MATCH FAIL 487 off, 1.0 m (rc 1).
- offset kit (LOD0 node moved 0.5 m + 0.4 rad): with fix PASS; red nosrcxf FAIL 487 off, 1.94 m.
## PC rows owed
- rockvar_gauge.gd on the real FTK kit (windowed or vulkan, as the header says). Expect PASS.
- The PC's "5 differ with ftkkit off" can't be reproduced here, because the cloud DFB rocks are stand-ins. If the new gauge still shows any on the PC, its first_bad line now names the mesh and both transforms.
## Not pushed to sync.
