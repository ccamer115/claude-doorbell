# DRK-01 Desert rock formations, set 1, round 2 (28 Nov 2026)

Dune-style sandstone formations for Desert Firebase, in our own low-poly faceted style.
Preview page: "Desert Firebase Rock Spires" artifact (picks land in its db doc `rocks/latest`).

## Files
- `models/<name>_lod0.glb` (close-up, 1,700–10,400 triangles: layered strata, erosion grooves, toothed crests) and `models/<name>_lod1.glb` (far, 130–640 triangles) — 10 models, 20 files. Swap at about 600 m (`lod_switch_m` in the manifest). Both share the same layers and colours. Metres, Y up, origin at ground level under the centre.
  Flat-shaded, colour painted per face (COLOR_0, linear), one material `drk_sandstone_vcol`, no textures.
  Every model has a 12 m skirt below y=0 so it sits on slopes without gaps.
- `rocks_manifest.json` — name, kind, height, footprint, triangle count, foot radius per model.
- `rock_placements_medium.json` — the ★ layout from the page (133 formations): model, x, z, yaw, scale, rule.
  `y_preview` came from the 16 m preview ground. In game, sample the 2 m height map at x,z
  (take the lowest of centre and a ring at 0.6 × foot radius, as the page does).
- `gen_rocks.py` — regenerates every model (numpy only, fixed seeds). Edit sizes there.

## Bringing it into the game (not done yet, no game source touched)
- One MultiMesh per model per LOD, split by the 2 km rock cells (rockcell): 10 to 20 draws per visible cell group. Or let Godot auto-LOD from lod0 if that proves cheaper.
- Touching-distance quality still wants a tiling rock detail texture or normal map on the material; the meshes alone are faceted at 3–5 m per face.
- Material needs vertex colour as albedo. NOT yet checked in Godot (lock was busy).
- Collision: one simple convex hull per spire, 2–3 for fins/arch/mesa (hitbox simplicity rule). Not built yet.
- Pathing: add footprints (foot radius × scale) as blocked discs before re-running bake_nav.
- Placement rules are written out on the page under "Where they go".
