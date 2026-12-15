# N27 shader cache: PC row (not flipped in project.godot)

Fiction: a video game.

## Why this is not shipped as a switch
- `project.godot:46` sets `shader_compiler/shader_cache/enabled=false`.
- That setting is read when the renderer starts, before any script runs. So it cannot have a `REACH_*_V70=off` env switch, and cannot follow the PLAY_SAFE rule.
- I'm handing it back as a PC row instead of flipping it unmeasured.
- Reason for keeping it as is until the row: there is no off line, so the PC numbers have to decide.

## Measured in the cloud
Setup: Godot 4.7.2, gl_compatibility, xvfb + llvmpipe.
- With `override.cfg` (this folder) next to project.godot, the GLES3 cache works: it wrote 4 files under `user://shader_cache` (CopyShaderGLES3, FeedShaderGLES3, PostShaderGLES3 ...) on the first run.
- With the setting off it wrote 0.
- The cloud has a software GPU, so its timings mean nothing for the PC.

## PC row M-N27
1. **Cache off (today):**
   1. Delete `%APPDATA%\Godot\app_userdata\Project Reach\shader_cache`.
   2. Launch PLAY twice.
   3. Record the first-shot and first-craft hitch ms (FIRSTSHOT / perf ledger lines) on the 2nd launch.
2. **Cache on:**
   1. Copy `override.cfg` next to the exe (an exported build reads it there) or next to project.godot.
   2. Delete the cache folder.
   3. Launch twice.
   4. Record the same numbers on the 2nd launch.
3. **Decide:**
   - If on is better and nothing looks wrong, flip `project.godot:46` to true (one line).
   - The warm-ups (lancewarm, firstshot, firewarm) stay either way.
   - The way back is to delete the line or set it false.
