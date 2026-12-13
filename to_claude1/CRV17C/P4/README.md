# P4: bake rock footprints into the far-field ground (L4 option b). Feasibility, numbers, go/no-go (13 Dec ~19:00Z, cloud). Fiction: a video game.

**Verdict: NO-GO as the fix for rock pop-in, and a small optional GO only as a flying-view test.** From the ground at 900 m, a baked footprint is 0.01 of a pixel tall, so a player on foot or in a vehicle can't see it. What reads as rocks there is the rock's silhouette, which only the 3D rock (L4 option a) gives. From the air (150-400 m up) a footprint at 900 m is about 1 px by 3.5 px, so a bake could add speckle there. The cheapest version costs 0 MB, 0 draws and one multiply in the ground shader. Kill date: Tue 15 Dec.

## How the far ground is shaded today (read in code)
- fps/v66/desert/terrain_view.gd builds the ground. groundskin_v66 is ON, so the fragment shader is terrain_skin.gdshader; terrain.gdshader is the same up to the material stage.
- Each fragment reads two 4 m splat maps over the ±6 km map: `splat0` RGBA = sand, packed, rock, strata; `splat1` RGB = glass, rubble, 0. Both are 3001 x 3001, loaded with ImageTexture.create_from_image, so they have no mipmaps. They weight six tiled material layers.
- **There is a free slot: `splat1.b` is written as 0** (tools/desert/gen_height.py line 7: "RGB = glass, rubble, 0") and never read, and the shader already fetches splat1 every fragment. So a rock layer there costs no texture memory and no extra fetch.
- Where to sample it: in fragment(), after `col` is summed, `col *= 1.0 - k * s1.b * fade`. Here fade = smoothstep(range_end - 100, range_end, distance to camera), so the dark patch appears only where the 3D boulder is not drawn and cross-fades with L4(a)'s fade band.

## Numbers (measured from data/v66/desert/props.json; p4.py, output p4.txt)
- **Boulders:** 24,268 (under 8 m). Footprint median 4.0 m (2.5-5.5 m), height median 2.3 m. All footprints together are 0.20% of the ground.
- **Bake time:** 0.3-0.4 s for the whole map in plain Python with numpy on one core, at any resolution. It needs only the placement file, so it can be generated offline as one step in gen_height.py, re-run whenever props.json changes.

| Bake texel | Texture | Memory | Solid texels per boulder | What it looks like (bake_compare_512m.png) |
|---|---|---|---|---|
| **4 m (in splat1.b)** | the existing 3001² | **0 MB extra** | 0.3 | faint grey smudges at the rock clusters |
| 2 m (own texture) | 6001² R8 | 36 MB (48 MB with mipmaps; BC4 18 MB) | 1.2 | round dots, one per boulder |
| 1 m (own texture) | 12001² R8 | 144 MB (BC4 72 MB) | 4.7 | real shapes; too big for this |

**Texel size needed to read at 900 m** (1920x1080, Godot's 75° vertical fov, numbers in p4.txt):
| View | One pixel on the ground at 900 m | A 4 m boulder's footprint |
|---|---|---|
| On foot (1.7 m eye) | 1.1 m across x **578 m along** | **0.01 px tall: invisible** |
| Vehicle (3 m) | 1.1 x 327 m | 0.01 px |
| Flying 150 m | 1.1 x 6.7 m | 0.6 px x 3.6 px |
| Flying 400 m | 1.2 x 2.9 m | 1.4 px x 3.4 px |
So from the air at 900 m the needed texel is about 2-3 m along the view, and the 4 m slot is just under that (a speckle, not a shape). On the ground no texel size helps. A boulder at 900 m is 3.7 px wide by ~2 px tall as a silhouette, and only geometry gives that.

- **Draw cost:** 0 new draws, because the ground mesh already samples splat1.
- **Frame cost (estimate, not measured: no GPU in the cloud):** one smoothstep and one multiply per ground fragment, well under 0.05 ms. The 2 m version adds one more texture fetch per ground fragment and +36-48 MB of video memory.
- **Risk: shimmer.** The splat maps have no mipmaps. A sparse dot layer seen from far up (beyond ~2 km, where a 4 m texel gets smaller than a pixel) will sparkle. Either fade the layer out past ~2 km, or give splat1 mipmaps (+12 MB).
- **Interface note:** splat1's blue channel is "0" in Astra's six-channel interface. Using it is a convention change for Astra's tools, not for the game; their sum-to-255 rule covers only the six weights.

## Go / no-go (planning rule 17)
- **For pop-in on foot: NO-GO.** It cannot be seen there. Fix the pop with L4 option (a): small cells, range from the rock's side, fade SELF. To hide the far edge on foot, the lever is the 3D range itself (or a cheap far LOD/impostor of the boulders), not the ground texture.
- **For flying views: optional GO, one cheap test only**, after (a) lands.
- **Test:** about 2 h. Bake into splat1.b in gen_height.py, add the 3-line shader multiply behind a new switch rockbake_v70 (OFF), red = switch off.
- **Two stills on the PC:** flying 150 m and 400 m over the rock field at (2250, 2250), looking 900 m out, switch on vs off.
- **Success:** Costa can see a difference in the stills and says it reads as rocks, and there's no visible shimmer in a 10 s fly-over clip.
- **Kill date: Tue 15 Dec end of day.** If the stills are not in front of Costa by then, or he can't tell on from off, drop it. It is not worth a slot in the V70 lock (Thu 17 Dec).
- Not recommended: the 2 m texture (+36-48 MB VRAM for dots that are still only visible from the air).

Files: README.md, p4.py (python3 -I p4.py data/v66/desert/props.json), p4.txt, bake_compare_512m.png (a 512 m square at the densest rock spot: the 4 m bake, the 2 m bake, the true footprints).
