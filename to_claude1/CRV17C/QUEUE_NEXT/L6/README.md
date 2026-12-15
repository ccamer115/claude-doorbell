# L6 (refill 22): a fresh joiner's first 5 minutes on a 6-player LAN, v7c (06:07Z 15 Dec, cloud)

## Rig
- **Tree:** 11273cdc + REVIEW_STACK_v6v7c (a9510084) + the I10/I6 joinerai .so in bin/. perfmon_v70 is ON.
- **Assets:** stand-in art (cloud placeholders), the live ridgefix height and a fresh desert nav bake.
- **Six Godots on 127.0.0.1**, using the survival env from SURVIVAL_JOIN.bat:
  - the host plus 4 warm joiners (tests/v69lan/six_hold.gd, SIX_N=6, a 420 s fight with packs and 4 scripted shots/s);
  - once the 4 warm joiners are in, a 5th **fresh** joiner (tests/v70l6/ri_fresh.gd).
- **The fresh-joiner probe** logs every frame:
  - wall ms;
  - for each hitch (> 33.4 ms, perfmon's line): what changed in that frame (nodes, objects, resources, static memory, physics/process ms, perfmon systems), plus a sample line every 5 s;
  - memory per peer: VmRSS of every process every 5 s (mem.tsv).
- **Two runs:**
  - (1) fresh joiner headless, pinned to its own core: frame times, hitches, memory;
  - (2) fresh joiner drawing (xvfb + llvmpipe on one core): **draw calls only**. Frame times in run 2 are software rendering and mean nothing.
- **Cloud caveat, the big one:** 5 Godots share 3 cores, so the **host ran at 3 fps (median, 1-7)**. Snapshots and the fight come at that cadence. Timings after the join are cloud-shaped; the PC row below is what counts.

## Results
| what | fresh joiner (run 1 unless noted) |
|---|---|
| join | SIX-JOIN host PASS, 6 of 6 in 130 s; fresh joiner welcomed on its first game frame, 17.5 s after launch (that first frame is the 17.5 s scene load) |
| hitches > 33.4 ms | first 60 s in game: **184** (worst 1,118 ms, after the load frame); 60-300 s: **68** (worst 94 ms) |
| memory (RSS) | host 1,035 MB; warm joiners 1,112-1,119 MB; fresh joiner 968 MB, reached by +30 s then **flat for 5 min** (static 596-598 MB). No peer grew. |
| draws (run 2, stand-in art) | median **263**, avg 349, max **423** per frame while in game (84 samples, 161 frames); under the 1,000 craft and 2,000 scene budgets |
| link | connected the whole time; RTT to the host about 196 ms (host at 3 fps) |

## Top 3 spikes (fresh joiner, after the load), with fixes
1. **1,118 ms at +1.1 s after the welcome** (process 905 ms, +152 MB, +325 objects): the FIRSTSHOT warm.
   - The log in the same frame: "FIRSTSHOT start (serve): 21 B8 carriers, 36 models and 4 sounds ... done in 1026 ms, 2 frames".
   - **Why:** a headless joiner has no desert load screen, so firstshot runs its serve path in the first game frame. A windowed joiner runs the same warm behind the load screen (desload waits for it).
   - **Fix:** none needed for players. For headless joiners (bots, soak rigs), serve could make one carrier per frame as the client path does. PC row 2 confirms the windowed joiner has no such spike.
2. **338 ms at +5.0 s and 130 ms at +1.2 s, inside physics** (physics 253 and 214 ms; nodes +34 and +98): the first physics ticks after "NET join: my body is net id 6".
   - **Guessed, not measured per call:** the desert collision tiles being built round the new body (terrain_collide refresh), plus the body and proxies arriving.
   - **Fix to try:** build the collision tiles round the welcome spawn point during the load, or cap tile builds per physics tick (e.g. 2). PC row 3 times it with --verbose on the joiner.
3. **264 ms at +3.5 s and 259 ms at +3.8 s** (memory +229 MB and then -203 MB, no new nodes): a big temporary allocation during the FX warms.
   - The log has WFXWARM done in 2,910 ms (119 materials and shaders) and DESWARM (163 materials) in that window.
   - **Why:** headless again: these warms run in game because there is no load screen.
   - **Fix:** same as 1. If PC row 2 shows the same pair on a windowed joiner, keep WFXWARM's material build behind the load screen.
- **Steady state (60-300 s):** 68 hitches, worst 94 ms, with **no change** in nodes, objects or memory. These look like the 3-fps host's snapshot bursts, not joiner work (guessed: cloud contention).

## PC rows owed (the real numbers)
1. **The PC with 6 Godots:** `GODOT=<exe> tests/v70l6/l6_run.sh pc 7811 render` (Git Bash). The fresh joiner opens a real window (no xvfb on Windows) and the rest are headless. Read L6 SUM and SPIKE from logs/l6_pc/fresh.txt, and draws from the L6 sample lines. Expect: host 60+ fps, the fresh joiner's in-game hitches far below 184, draws as above or higher with real art.
2. **A real LAN pair** (the PC hosts, the laptop joins fresh with the PLAY bat): watch for a hitch over 250 ms in the first 10 s. If spikes 1 and 3 do not appear, the cloud ones were the headless path.
3. **Spike 2 attribution:** the same run with `--verbose` on the fresh joiner. Look in the first 10 s for terrain_collide tile builds and for which nodes arrive in the 250 ms physics frames.

## Files
- **l6_fresh_joiner_probe_tests_only_on_v6v7c_i6.diff** (sha256 4681e9fb): tests/v70l6/l6_run.sh and ri_fresh.gd, test code only.
- **logs_head/:** fresh.txt (samples, SUM, SPIKE lines), mem.tsv, host_six.txt.
- **logs_render/:** fresh.txt (draw samples), mem.tsv.
- There is no red here: this is measuring only, and nothing passes or fails.
