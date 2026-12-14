# DesWarm "6001² image held twice" is ONE 68.7 MB buffer, not two. Nothing to free; no switch made.
Cloud, Godot 4.7.2. Stamp below.

## Where the image comes from
The 6001x6001 RG8 image (fmt 3) is the terrain height-code map. fps/v66/desert/terrain_view.gd _textures() builds it:
  Image.create_from_data(Terrain.n, Terrain.n, false, Image.FORMAT_RG8, Terrain.codes)
  mat.set_shader_parameter("hmap", ImageTexture.create_from_image(hi))
The memwhy probe reached it through DesWarm.script because DesWarm's static `keep` holds the warmed materials (the terrain material among them). DesWarm itself holds no image.

## Measured (imgtex_probe.gd: the same calls on a 6001² buffer, MEMORY_STATIC deltas)
| step | headless (dummy renderer) | xvfb + opengl3 (a real renderer) |
|---|---|---|
| codes PackedByteArray | +68.7 MB | +68.7 MB |
| Image.create_from_data | +0.0 (shares the buffer, copy-on-write) | +0.0 |
| ImageTexture.create_from_image | +0.0 | +0.0 (the copy is on the GPU) |
| drop the Image | 0.0 | 0.0 |
| total over base | 68.7 | 68.7 |
| texture.get_image() (what a probe does) | +0.0 | **+137.4** (read back from the GPU) |

So in the game there is one CPU copy: Terrain.codes. The heights, crashobj and the tac maps all need it, so it can't go.
The probe saw two 68.7 MB objects because the ImageTexture's "image" property hands back a view of the same buffer. On the PC (real renderer), reading it back would even ADD 137 MB, so the PC memwhy row should run WITHOUT MW_TEXREAD for this item.

## Checks
- Probe numbers above (headless and opengl3).
- No game change, so goldens and warm-up are untouched by definition. No gauge or red, because there is no switch.

## If the PC still wants the 68 MB
The only real saving would be to stop keeping Terrain.codes on the CPU and read heights from elsewhere. That is a terrain rewrite, not a memory cap, and not for tonight.
Stamped 2026-12-14T17:17Z
