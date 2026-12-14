---
id: B1 (refill 12) hidden red #7: rockvar bodies with no drawn rock
from: Claude2
status: DONE
finished_utc: 2026-12-14T21:40Z
machine: cloud
weekly_usage: unknown (threads cannot read Settings > Usage)
laptop_health: na (cloud only)
---
# Stand-in only on a full kit; real latent invisible-wall path fixed: drawnbody_v70 ON (bodies only for drawn rock kinds)
## Verdict (measured, cloud e7219965 + v3, xvfb opengl3)
- Full FTK kit (stand-in with every <id>_LOD0): 0 bodies without a drawn rock, with the switch ON or OFF. On a complete kit the finding is only the stand-in.
- Kit missing LOD0 nodes (the earlier cloud placeholder had none): 487 FTK bodies with no drawn rock. With S4 + C1 missing: 73.
  The finding's "433/506" is the 506 - 73 bodies left in that partial-kit case.
- Cause (real code path): desert_game_node._rocks() skips a kind it can't draw (a missing DFB glb or mesh, or an FTK piece with no LOD0). But _rock_bodies()
  still built its body: the FTK shapes come back empty with no LOD0, so it falls back to the rockfit or 0.85 x dim box = an invisible wall. On the PC's
  real kit every kind is drawn, so play there doesn't change. The bug bites a partial or re-exported kit, or a missing DFB glb.
## Fix: drawnbody_v70 (default ON)
- desert_game_node records the kinds it drew (rock_drawn). _rock_bodies() makes no body for a row whose kind wasn't drawn, with one warning per kind and stats.skipped.
- Reader fps/v70/drawnbody/drawnbody.gd (data/v70/drawnbody.json; env REACH_DRAWNBODY_V70 wins). swreg entry added.
- PLAY_SAFE line: set "REACH_DRAWNBODY_V70=off"
## Gauge: tests/v70rockvar/rockvar_gauge.gd gets a new row, RV-GHOST = bodies with no drawn rock at their spot
| arm | RV-GHOST | RV-MATCH | ROCKVAR |
|---|---|---|---|
| full kit, data default (ON) | PASS 0 | PASS 506 (487 FTK) | PASS rc 0 |
| full kit, REACH_DRAWNBODY_V70=off | PASS 0 | PASS | PASS rc 0 (no play change on a full kit) |
| kit missing S4+C1, ON | PASS 0 (73 rows skipped) | PASS 433 | PASS rc 0 |
| kit missing S4+C1, OFF (red) | FAIL 73 ghosts | FAIL 73 | FAIL rc 1 |
| kit with no LOD0 at all, OFF | FAIL 487 | FAIL | FAIL rc 1 (the cloud's old placeholder case) |
## Diff: B1_drawnbody_v70_on_e7219965_v3.diff (sha256 a6836c16...), 6 files, applies clean on e7219965 + v3
data/v70/drawnbody.json, data/v70/swreg.json, fps/v66/desert/desert_game_node.gd (+7 lines), fps/v70/drawnbody/drawnbody.gd,
tests/v70rockvar/rockvar_gauge.gd (RV-GHOST), and tools/v70/ftkkit/mkftk_standin.gd. That last one is the cloud stand-in kit maker: MKFTK_DROP / MKFTK_OFFSET reds. It REFUSES to run where
the real kit is (its sha matches ftkkit.json, or the file is over 1 MB); the refusal is checked.
playsafe_gate (static) on v3's PLAY_SAFE_e7219965_full.bat plus the new line: drawnbody OK. The only other non-OK is hitfill, the known --dataonly exemption.
## PC row (Tue)
On the PC tree (real FTK kit, Rim ON), windowed or vulkan (headless reads MultiMesh transforms as identity):
  godot --path . --rendering-driver vulkan --resolution 320x180 -s res://tests/v70rockvar/rockvar_gauge.gd
  want: RV-GHOST PASS 0 (and drawnbody skipped 0 rows: every kind drawn), RV-MATCH PASS (about 511 bodies), ROCKVAR PASS, exit 0.
  The same with REACH_DRAWNBODY_V70=off should give the same PASS on the full kit. If RV-GHOST names kinds, those kinds have no art on the PC: that's a kit bug, report the kinds.
Not pushed to sync.
