# Z_DRAWPASS: one crowd draw pass a frame (crowdpass_v70, ON). R4 hot spot 4, C++ soldier lane. Claude2 cloud, 15 Dec. Fiction: a video game.

## Result
**The GDScript version alone wins, with the same draw output, so no native code is built.** In the R4 200-soldier desert fight (cloud CPU, profiler on, 1,800 frames), the per-frame draw work went from **3.53 to 2.63 ms a frame (-0.90 ms, -26 %)**. Every one of 600 frames draws exactly the same thing with the switch on and off. Cloud ms are a proxy; the PC row below gives the real number.

| per frame (cloud, profiler) | off | on |
|---|---|---|
| soldier._process (total, incl. take) | 3.527 ms | 0.462 ms |
| CrowdPassV70 pass (total) | - | 2.170 ms |
| **draw work** | **3.527 ms** | **2.632 ms** |
| take() calls | 364,388 | 33,040 (riders/dead/first frame only) |
| fight check: kills / shots | 48 / 2,348 | 48 / 2,348 (same fight) |

Where it came from: take() + soldier dispatch 2.45 -> pass 2.17; ProxyRig.far 0.146 -> 0 (only called for LAN proxies); _pool_key 0.128 -> 0 (cached in a dict); soldraw on/value 0.21 -> 0 (read once a frame); _phase_bin 1.00 -> 0.74 (no default Array a call, step_len lookup cached); card_covers 0.20 -> 0 (has_meta first; there are no cards in this fight). Logs: logs/PROFILE_off.tsv, PROFILE_on.tsv (the whole profiler tables), scout_off/on.txt.

Native: not needed for this cut. What is left in the pass is about 2.2 ms cloud a frame (the walk-phase stride call into motion.step_len ~0.49, the loop itself ~0.55, the rest of take). A C++ CrowdPass (one call per frame over packed positions, velocities, keys) could take most of that, but it needs a reach_soldier rebuild plus a Windows DLL, so it's an L-size lane job. The GDScript pass stays as its fallback. Decide after the PC row.

## What changed (crowdpass_v70, default ON; PLAY_SAFE `set "REACH_CROWDPASS_V70=off"`)
- fps/v70/crowdpass/crowdpass.gd: the switch module. It also defines a node created beside CrowdV66 (process_priority -1000, so it runs before every soldier).
- fps/v66/crowd/crowd.gd: pass_frame(d) walks the director's children in order (the soldiers' own process order) and makes take()'s decision for every eligible soldier: alive, has a model and motion, not riding, Motion.external_render off. The per-frame reads happen once. The answer is left on the soldier (cp_f, cp_take). take() itself is untouched (off path, riders, the dead).
- fps/merge02/soldier.gd: _process reads CrowdPassV70.result(self). If the result is 1 he was drawn by the crowd (the pass did the proxy rig); if 0 he draws himself; if -1, take() is called as before.
- Red arm REACH_CROWDPASS_CONTROL=skew: the pass shows every far walker one walk pose later. It is registered in swreg controls and never set in the game.

## Checks
- **Same output gauge (written before the pass code):** tests/v70drawpass/run.sh. dp_hash.gd hashes, per frame (600 frames after a 10 s warm-up, 200 soldiers, seed 2): every crowd list's instances (as a sorted set), the hidden set, and each self-drawn model's place.
  - off vs off: identical (the fight is deterministic).
  - **on vs off: identical on all 600 frames.** About 200 crowd instances and 12 own models a frame.
  - Red skew: differs on **600 of 600** frames.
  - The gauge's own run: logs/gauge_run.txt.
- Neighbours: soldraw PASS, mergecap PASS, reapcap PASS. tests/v66crowd probe_crowdpop FAILs at setup ("Covenant alive 0") with the switch on AND off, so it is the same cloud failure either way, not this change.
- Gates on the tree: swreg GREEN (with the control arm), playsafe GREEN (311), hdr GREEN, swdoc GREEN, dupkeys GREEN, u5scan GREEN, ticklint GREEN, deadcode PASS, netdoor GREEN.
- Found on the way: the R4 scout (tests/v70cppscout/scout.gd) read desert_map.json pois as arrays. They are {x, y, z}, so every squad spawned at the origin (5 SCRIPT ERROR lines; the R4 numbers came from that fight). Fixed in this diff, and both arms here use the fixed fight.

## PC ms row (owed): PC_ROW_CROWDPASS
Tree: PC main 40c89b29 + v7d + this diff. Git Bash:
```
GODOT=<godot.exe> tests/v70drawpass/prof.sh /tmp/cp_off.tsv 6077 REACH_CROWDPASS_V70=off
GODOT=<godot.exe> tests/v70drawpass/prof.sh /tmp/cp_on.tsv 6078 REACH_CROWDPASS_V70=on
GODOT=<godot.exe> tests/v70drawpass/run.sh
```
| Row | Expected | Tolerance | A fail means | Flip OFF first |
|---|---|---|---|---|
| CP1 same output | `DRAWPASS GAUGE GREEN` (on == off on 600 frames, skew red differs) | none | the pass draws something different from take() | `REACH_CROWDPASS_V70=off` |
| CP2 draw ms | soldier.gd _process total (off) vs _process + CrowdPassV70._process totals (on), per frame: on <= 0.80 x off (cloud: 0.75) | GUESS: PC saving ~0.35-0.5 ms a frame (cloud 0.90 x the R4 PC/cloud ratio ~0.4-0.55) | no gain on the PC: keep ON only if CP1 is green and the gain >= 0 | `REACH_CROWDPASS_V70=off` |
| CP3 same fight | SCOUT kills/shots equal in both arms | none | the switch changed the sim (it must not) | `REACH_CROWDPASS_V70=off` |

## Files
- crowdpass_on_40c89b29_v7d.diff (2ece2909). Base: 40c89b29 + REVIEW_STACK v7d (no v7e diff exists). 12 files, including the R4 scout rig (tests/v70cppscout, tests only) with the pois fix, and the perfmon header line the hdr tool adds for it.
- PLAY_SAFE_40c89b29_v7e_crowdpass.bat (4cc8e74a) = the v7e bat + the one line.
- logs/: profiles, scout lines, hash files (off, on, red), gauge run.
