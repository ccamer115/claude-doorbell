# CRV17C V3: rockbake_v70 game code (P4 second arm), MONDAY, DEFAULT OFF (Claude2, cloud, 13 Dec 2026 ~19:35Z)
Fiction: a video game. Diff on v3 (8d973774 + I5 v3; also applies with main 895bbfae, N1/N1b, M7, R2's MONDAY_STACK: none of them touch terrain_view.gd's `_ready`). The cut stack is not touched. Design and numbers: CRV17C/P4/README.md, "SECOND ARM" section.

## What it does
- **One hook line** in `fps/v66/desert/terrain_view.gd _ready()`, right after `_textures()`: `RockBake.apply(mat)`.
- `fps/v70/rockbake/rockbake.gd apply()` (switch on only):
  1. **Bakes** the 1 m layer at load from the LIVE props.json (Loader.json, the same rows the rocks are drawn from). The box is set in data: x -1,500..-476, z -1,000..24, 1,024 px.
     - Single channel L8.
     - Value 1 under the footprint ellipse (dim x/z, yaw), then a (1 - d/w)² skirt over w = max(1 m, 0.6 x height), 2x2 supersampled. This is the same rule as the offline `tools/v70/rockbake/bake_rockao.py`.
     - Takes 250-305 ms in the cloud (GDScript, one core).
     - On the Rim props it finds 469 boulders in the box. The P4 offline bake on data/v66/desert/props.json found 423.
  2. **`generate_mipmaps()`**, then ImageTexture: 10 levels, 1.33 MB on the card.
  3. **Injects 4 lines into a NEW Shader** made from the ground material's own shader code:
     - the uniforms `rock_ao : filter_linear_mipmap_anisotropic, repeat_disable` and `rock_box` (x0, z0, size, strength);
     - one fetch at the top of `fragment()` (uniform control flow, so mips and aniso see real derivatives), with a smoothstep and an in-box mask;
     - `col *= 1.0 - rb_a;` before `ALBEDO = col;`.
     - It works with both ground shaders: terrain_skin.gdshader (groundskin on) and terrain.gdshader (groundskin off).
- **The shader FILES are not edited**, so OFF = byte-identical shaders and material. If an anchor is missing, the ground is left alone with one warning.
- Strength 0.45 (data `values.strength`, a guess to tune on the stills).
- Data `data/v70/rockbake.json`: flags.rockbake_v70 **false**; values box, res, strength.
- **Env `REACH_ROCKBAKE_V70=on|off` wins. PLAY_SAFE.bat line: `set "REACH_ROCKBAKE_V70=off"`.** For the PC test: `set "REACH_ROCKBAKE_V70=on"`.

## Gauge `tests/v70rockbake/run.sh` (wraps rockbake_gauge.gd; real renderer: lavapipe in the cloud, the GPU on the PC)
| row | ON (`REACH_ROCKBAKE_V70=on`) | RED env off | data default (no env) |
|---|---|---|---|
| APPLY (shader replaced, rock_ao set, strength > 0), both shaders | ok | **FAIL** | **FAIL** |
| SAMPLER is filter_linear_mipmap_anisotropic, both | ok | **FAIL** | **FAIL** |
| MIPS = 10 levels, both | ok | **FAIL** (0) | **FAIL** |
| FILES: shader files on disk unchanged | ok | ok | ok |
| COMPILE: one frame drawn with the injected shader, 0 `SHADER ERROR` | ok (0) | n/a (original drawn) | n/a |
| BAKE: GDScript bake vs python `bake_rockao.py` on the same props and box | **worst diff 0/255**, 423 boulders | - | - |
| result | **PASS** rc 0 | **FAIL** rc 1 | FAIL rc 1 |

- **Compile control (seen failing):** `CTL=--control=badshader` breaks the injected line on purpose. The log shows `SHADER ERROR: Unknown identifier ... 'rb_a_typo'`, and the gauge FAILs with shader errors 2. So the COMPILE row really reads the compiler.
- **Commands:**
  - `REACH_ROCKBAKE_V70=on GODOT=<godot> tests/v70rockbake/run.sh on <rockao_1m.png>` (the ref PNG: `python3 -I tools/v70/rockbake/bake_rockao.py data/v66/desert/props.json <dir>`)
  - `REACH_ROCKBAKE_V70=off ... run.sh red`
  - `CTL=--control=badshader REACH_ROCKBAKE_V70=on ... run.sh badshader`
  - On the PC (git bash) run.sh skips lavapipe on its own.
- The shimmer model `tests/v70rockbake/shimmer_sim.py` rides along. It PASSes with mips + 4x aniso; `--control=nomip` FAILs.
- Outputs: gauge_on.txt, red_env_off.txt, data_default_off.txt, control_badshader.txt, logs/.

## Not measured (PC rows; W1 runbook row 12 has them)
1. **Fly-over clip:** 10 s at 150 m and at 400 m up, from 300 m east of the box (x -176, z -488) looking at its centre (x -988, z -488). Switch on vs off. **Pass:** no visible shimmer.
2. **Stills:** the 2 air views + 9 eye-level pairs at 5/10/20 m from the 3 rocks in CRV17C/P4/second_arm/rockao_eyelevel.json. (Those positions are from data/v66/desert/props.json; on Rim props pick any boulder in the box.) Costa: does the contact patch or speckle read as rocks?
3. **Frame cost:** expected under 0.1 ms (one fetch per ground fragment). Load: +~0.3 s bake.
- **The cloud cannot show the look:** the ground's height and splat maps are PC data, so the plane in the gauge proves only that the shader compiles.
- **Kill date: Tue 15 Dec end of day** (unchanged).

Files: README.md, V3_rockbake_v70_MONDAY_on_v3.diff (7 files: 1 hook line + data, reader/baker, gauge + runner, shimmer model, offline bake), outputs above, logs/, SHA256.txt.
