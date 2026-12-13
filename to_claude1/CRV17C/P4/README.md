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

---
# SECOND ARM (Claude1 6321558016, 18:50Z): a 1 m/px rock layer over a 1 km box next to Anvil (13 Dec ~19:25Z, cloud)
**In short:** it is cheap: 1.0 MB of video memory (1.33 MB with mipmaps), one extra texture fetch per ground fragment, 0 draws, and a 0.08 s bake. The shimmer risk is solved by mipmaps **plus anisotropic filtering**. Plain trilinear did not help in my model. The look (contact shadow at eye level; speckle from the air) can only be judged on the PC stills. Same switch, rockbake_v70 (OFF), and the same kill date, **Tue 15 Dec**. Files are in `second_arm/`.

## The box and the layer (measured, data/v66/desert/props.json; `second_arm/bake_rockao.py`, output `rockao_1m.json`)
- **Box:** x -1,500..-476, z -1,000..24 (world m), 1,024 m square, west of Firebase Anvil (Anvil is at 0,0, pad 300 m; the box's near edge is 476 m out). Of every 1 km box next to the pad, it has the most boulders: **423**.
- **Layer:** 1,024 x 1,024 single-channel 8-bit, linear (not sRGB), **1 m per texel**. Texel (row i, column j) covers x0+j..+1, z0+i..+1, so `uv = (world.xz - box.xy) / 1024`.
- **Value:** how much to darken (0..1):
  - 1 under the rock's footprint: an ellipse from the prop's dim x/z, rotated by its yaw, like the drawn rock;
  - then a soft contact skirt falling off as (1 - d/w)² over w = max(1 m, 0.6 x rock height) outside it;
  - supersampled 2 x 2 per texel.
- Each boulder touches 25.6 texels and fills 8.2 solid ones. The 4 m whole-map slot gave 0.3, so at 1 m a boulder reads as its own shape: `second_arm/rockao_preview.png` shows the whole box on the left and a 120 m crop on the right.
- **Bake:** 0.08 s, plain Python with numpy. The PNG is 20.9 KB. It needs only props.json: run it offline after any props change, and ship the PNG in data/v70/rockbake/ (or bake it at load; it is fast enough either way).

## Cost
| | value |
|---|---|
| Video memory | **1.0 MB** R8, **1.33 MB with the mip chain** (BC4: 0.5 / 0.67 MB) |
| Draws | 0 (the ground mesh already draws every ground fragment) |
| Shader | +1 texture fetch (anisotropic, mipmapped), 1 box test, 1 smoothstep, 1 multiply per ground fragment. Estimate well under 0.1 ms at 1080p; not measured (no GPU in the cloud) |
| Load | Image load + generate_mipmaps on 1 MB: a few ms (E) |

## How the ground shader samples it (terrain_skin.gdshader, 6 lines, behind rockbake_v70)
```glsl
uniform sampler2D rock_ao : filter_linear_mipmap_anisotropic, repeat_disable;   // NOT source_color: linear data
uniform vec4 rock_box = vec4(-1500.0, -1000.0, 1024.0, 0.0);   // x0, z0, size; .w = strength (0 = off: the switch writes 0)
// in fragment(), next to the other derivative-using fetches (uniform control flow, so mips and aniso see real derivatives):
vec2 ruv = (wpos.xz - rock_box.xy) / rock_box.z;
float ra = texture(rock_ao, ruv).r;
float rin = step(0.0, ruv.x) * step(ruv.x, 1.0) * step(0.0, ruv.y) * step(ruv.y, 1.0);
ra = smoothstep(0.0, 1.0, ra) * rin * rock_box.w;               // smoothstep hides bilinear facets when one texel spans 40-165 px up close
// after col is summed, before ALBEDO:
col *= 1.0 - 0.45 * ra;
```
- Loader, in terrain_view.gd next to splat1: with the switch on, `img = Image.load_from_file(...)`, then `img.generate_mipmaps()`, then `ImageTexture.create_from_image(img)`. Set `rock_box.w` to 1.0. With the switch off, `rock_box.w` stays 0, so the fetch is still made but multiplies by 0 (or skip the uniform entirely).
- **Eye level (a):** the 3D boulder is drawn there, so this is a contact shadow under it, with no distance fade. At 5 m one texel is ~165 px across, at 20 m ~41 px, so the patch is a soft blur, not a crisp edge. That is the right look for contact shadow (E). The sun's real shadow still comes from the shadow map; this adds the dark ring where rock meets sand.
- **From the air (b):** the same layer gives a dark speckle under each rock cluster. Here 1-2 texels land per pixel (measured median 2.33 at 150 m up, 1.44 at 400 m up, over the box).
- 0.45 is a start value (E). Tune it on the PC stills.

## Mips and shimmer (measured on a CPU model: `second_arm/shimmer_sim.py`)
- **Model:** flat ground; a 1920 x 1080 camera with 75° vertical fov, 300 m east of the box, flying west at 1 m per frame; 20 frames at 150 m and at 400 m up. Every 4th pixel is sampled three ways against an 8 x 8 supersampled "truth".
- **Shimmer** = mean frame-to-frame change of (sample - truth), divided by the layer's mean, so it counts change that is not in the scene. **Error** = RMS vs truth, same scale.

| sampling | 150 m up: shimmer / error | 400 m up: shimmer / error |
|---|---|---|
| no mipmaps (how the splat maps load today) | 0.43 / 2.72 | 0.23 / 1.55 |
| mipmaps, plain trilinear (`filter_linear_mipmap`) | 0.77 / 3.30 (worse) | 0.37 / 2.08 (worse) |
| **mipmaps + anisotropic, 4x (Godot's default level)** | **0.064 / 0.50** | **0.061 / 0.34** |
| mipmaps + anisotropic, 16x | 0.033 / 0.18 | 0.061 / 0.34 |

- **So:** at these grazing angles the pixel footprint is 2-6x longer than it is wide. Plain trilinear picks the LOD from the long side, over-blurs and swims. Anisotropic sampling picks it from the short side and takes taps along the long side.
- **Rules:**
  1. Make mipmaps at load (`generate_mipmaps`).
  2. Use `filter_linear_mipmap_anisotropic`.
  3. Keep the soft skirt so mip 0 has no one-texel spikes.
- **Gauge:** PASS = the shipped path (mips + 4x aniso) shimmers at most half as much as no-mip, with no more error. Seen failing: `--control=nomip` (the layer loaded without mipmaps) gives `SHIMMER GAUGE FAIL`, rc 1 (`shimmer_red.txt`). PASS is in `shimmer_on.txt`, and the 16x numbers are in `shimmer_on_16x.txt`.
- **Limit:** this is a CPU model, not the GPU. Real hardware anisotropic filtering differs in detail. The 10 s fly-over clip on the PC remains the real check.

## Stills on the PC (switch on vs off, same camera)
- **Air:** camera 300 m east of the box's east edge (x -176, z -488), at 150 m and at 400 m up, looking at the box centre (x -988, z -488). The box then spans ~300-1,300 m of range.
- **Eye level (a):** three boulders from `rockao_eyelevel.json`: (-1386.6, -407.6), (-1383.8, -145.0) and (-1318.3, -780.3). Camera at 1.7 m eye height, 5, 10 and 20 m south-west of each rock, looking at it: 9 pairs.
- **Success:** Costa can see the contact patch at eye level, or the speckle from the air, and says it helps. There is no shimmer in a 10 s fly-over. **Kill: Tue 15 Dec end of day**, same as arm 1.

## If it works
- Covering the whole 12 km map at 1 m would be 144 MB, so don't.
- Instead, use one 1 km tile per fight area, or a 2 m layer over the 2 km ring (2,048², 4 MB, 5.3 MB with mips). The same shader works with a different `rock_box`.
- Several tiles can live in a Texture2DArray indexed by box (E).

Second-arm files (`second_arm/`):
- bake_rockao.py: `python3 -I bake_rockao.py data/v66/desert/props.json OUT [x0 z0 size res]`
- rockao_1m.png / .json, rockao_eyelevel.json, rockao_preview.png
- shimmer_sim.py, shimmer_on.txt, shimmer_on_16x.txt, shimmer_red.txt
