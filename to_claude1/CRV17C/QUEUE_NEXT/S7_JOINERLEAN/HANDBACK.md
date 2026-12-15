# S7 lean joiner: measured at 6 players. No switch shipped: nothing joiner-only is big, and the one trim tried (headless frame cap) did not help the host.
Cloud, 15 Dec ~09:10Z. Base: 40c89b29 (v7d base) with the cloud stand-in art (ph glbs, stand-in heights). The art numbers below are NOT the laptop's real art. The code, world data and per-player numbers are real.

## Measured (real ENet: 2 to 6 processes on 127.0.0.1, SURVIVAL_JOIN env, tests/v70joinerlean/jl_lan.sh)
| run | host static | joiner static (peak) | joiner RSS | notes |
|---|---|---|---|---|
| 1 joiner (t1) | 551 MB | 516 MB (614), windowed | ~2.7 GB windowed | llvmpipe keeps the "GPU" in RAM, so windowed RSS is not a laptop number |
| 6 players (p6: host + 5) | 559 MB | 540 MB (630), headless x4; 516 (603) windowed | ~790 MB headless | +5 to 6 MB a player on a joiner (proxies), +2 MB on the host |
| draws (windowed joiner, spawn view) | - | 199 draws, 1,176 objects, 1.18 M prims; VRAM 225-241 MB (tex 170, buf 54-70) | | biggest texture = the terrain height map (6001² RG8, 68.7 MB real) |
- "~1 GB a peer" = one game process (about 540 MB static, about 790 MB RSS, plus the GPU driver on a real card). It is NOT per player in the game: a joiner grows about 5 MB for each extra player.
- Where a joiner's memory goes (load ledger + node census): the terrain codes (68.7 MB, needed by heights/crash/tac maps; R3_17 deswarm handback), city merged meshes, rocks (+62 MB at "d: rocks"), cities/occluders (+60 MB), the HUD (+44 MB) and 12,760 CollisionShape3D / 762 static bodies in the desert.
  - The joiner needs all of these to move (it predicts its own body on the world collision) and to draw.
  - The joiner already runs no AI: it gets NetClientSoldiersV67, not MergeSoldiers/director.
- Warm-up keeps (deswarm, warmsweep, wfxwarm, firstshot, firewarm, lancewarm, poolwarm, stormwarm, preload all off on one joiner, run w2): 509 vs 523 MB static (-15 MB, 3 %), VRAM unchanged. Not worth the first-use hitches.

## Trim tried and DROPPED: leanjoin_v70 (a headless joiner caps frames at 30)
Why it was tried: an uncapped headless joiner (soak and pair bots) spins about 95 % of a core.
Pair A/B, host + 2 headless joiners, 90 s play window, two rounds in opposite order:
| | host fps (p99 ms) | joiner fps | joiner CPU |
|---|---|---|---|
| ab off | 98.4 (40) | 100.7 / 100.8 | 90-100 % |
| ab on | 80.0 (104) | 27.3 / 27.5 | 60-95 % |
| ab2 on | 89.5 (78) | 28.9 / 29.0 | 62-82 % |
| ab2 off | 93.2 (55) | 90.2 / 97.8 | 91-100 % |
- Joiner CPU fell about 27 %, but the host got worse in both rounds (-4 % and -19 % fps, p99 up).
- With 6 processes on 4 cores (ljoff), the joiners only reach 16-22 fps, so a 30 cap never bites where it would matter.
- Physics and net at 60 Hz dominate a headless joiner, not frames.
- Per the no-OFF rule it is not shipped. Code and gauge are kept in dropped_leanjoin/ for the record.
- A windowed same-machine cap was not built: Costa, 28 Nov (desuncap_v66): "don't add a cap for now".

## Delivered
- S7_joinerlean_probe_tests_only.diff (sha fab20dc4, on 40c89b29):
  - tests/v70joinerlean/jl_probe.gd: JLMEM / JLDRAW / JLNODE / JLRES / JLTEX / JLMESH / JLFPS per process.
  - tests/v70joinerlean/jl_lan.sh `<label> <port> <joiners> [K=V]`: JLW="1 2" makes those joiners windowed; JLENV<j> sets env for one joiner; samples CPU and RSS.
  - Tests only, no game change.
- logs/ for every run quoted.

## PC / laptop row owed (the real art): run on the laptop
`JL_S=60 bash tests/v70joinerlean/jl_lan.sh lap6 26414 5`, plus one windowed joiner (real GPU). JLTEX / JLMESH then name the real biggest textures and meshes. Only real art can show a texture-side trim.
