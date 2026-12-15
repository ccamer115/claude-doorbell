# W9 (refill 32, Costa playtest n48 + n53): PC rows C29/C30 written; cloud proxies point at cold loads on the first kill (n48), nothing conclusive for n53 (15 Dec ~09:50Z, cloud)
No fix is claimed without a quiet-PC reading (Rule 12). Files: w9_rows_on_v7d.diff (sha256 f5133621..., 6 files, tests only, applies on 40c89b29 + v7d), cloud_logs/.

## n48 hitch at the first enemy-ship explosion -> PC row C29 (tests\v70w9\PC_ROW_W9_KILL.bat, ~6 min)
- Harness tests/v70w9/kill_frames.gd:
  - Boots the desert survival game.
  - Launches two pooled Cicadas through the pilot's own launch() and holds them 300 m ahead in view.
  - Destroys ship 1 with the crash lane's own call (AirDmg.destroy). This runs the crash manager, the wreck and the survdrop CFX-01 blasts.
  - Destroys ship 2 the same way 6 s later.
  - Times every frame and lists the res:// files (from fps/ code) that loaded cold at kill 1.
- Cloud proxy, headless (CPU only: no GPU shader builds), stand-in art. Measured over 5 runs; 2 of them ran in parallel, so they are noisy:
  - The kill frame itself (+0): kill 1 = 56.6 / 60.8 / 67.6 / 72.6 ms; kill 2 = 24.4 ms. With the cold files prewarmed, kill 1's +0 frame is under 32.5 ms (not in its top 5).
  - Over-budget sum (frames past 16.7 ms in the 2 s after the kill): kill 1 = 312 / 655 / 672 / 878 ms; kill 2 = 34 / 97 / 153 / 926 ms.
    The later frames (+35..+56) are the wreck reaching the ground, and they come back on every kill. That part is not first-only.
  - The cold list is the same 11 files in every run (tests/v70w9/kill_cold_cloud.txt):
    - CFX-01 blast.gd, shake.gd, cfx_flare.gdshader, fb_lobe.gdshader
    - wreckrest.gd, e2hold.gd, crushcover.gd, hookwire.gd
    - squad move.gd, pathstep loader.gd / step.gd
    - Kill 2 loads nothing new.
  - Caveat: windowed builds already bury one CFX-01 blast under the sand in view (wfxwarm _bury69, skipped headless). So the PC's own cold list should be shorter.
    The C29 row prints the PC's list.
- C29 arms, ABAB x2: DEFAULT vs PREWARM (those 11 files loaded and kept before the kill). Read kill_frame_ms kill1 +0 vs kill2 +0, and the COLD lines.
- Suspected fix (not built): add what the PC row still lists as cold to the load-screen preload list (data/v66/preload.json, the preload_v66 / preload_seen path).
  I'll build it as a switch with a gauge once C29 shows PREWARM < DEFAULT on the quiet PC.

## n53 ~45 FPS flying the Trebuchet -> PC row C30 (tests\v70w9\PC_ROW_W9_AIR.bat, ~15 min)
- Harness tests/v70w9/air_frames.gd:
  - Seats the pilot (--actor=vulture = the Trebuchet).
  - Carries the craft on one fixed straight line (heading 225, 120 m/s, --agl), so every arm draws the same path.
  - Logs frame ms, draw calls, primitives, and process / physics ms.
  - --hide keeps the same seat and camera with the craft's own meshes hidden.
- Arms:
  - TREB150 = craft cost + world from the air
  - TREB150_HIDE = world from the air
  - DRAW150 = the Drawbridge on the same line
  - GROUND = 2 m up, hidden
  - TREB150_NOFOG = flyinfog_v70 off
  - 2 passes. 45 FPS = 22.2 ms.
- Cloud proxy (xvfb + llvmpipe, ~1 fps, so the ms are meaningless). The draws and primitives are real counts, but they come from stand-in craft art:
  - Hidden craft: 2 m up 356 draws / 2.05 M primitives; 150 m up 356 / 2.05 M. The view from the air draws no more than the ground view in this proxy.
  - flyinfog off at 150 m: 354 draws / 1.95 M primitives. The flyinfog ring + morph adds ~0.1 M primitives (+5 %) and 2 draws.
  - The real Trebuchet model's draws, its fans (trebfan) and its glows cannot be measured here (stand-ins). TREB150 - TREB150_HIDE on the PC answers that.
- Whole-scene primitives are ~2 M everywhere: worth a look on its own (terrain tiles), but that cost is the same on foot.

## Not done / notes
- The cloud tree is /home/user/w/v7d = 40c89b29 + v7d + viewgate. It has 9,443 gitignored stand-in art files (list v7d_standins.txt in the home dir) and real heights copied from the flyinfog rig.
- The C29 and C30 row ids were taken as the next free C numbers (C20-C28 used today). Rename them if the stack's PC row list has moved on.

## UPDATE ~10:15Z: killwarm_v70 built and ON (coordinator: ship it now and let C29 confirm on the PC)
- What it does: data/v70/killwarm.json values.paths holds the 11 cold files. fps/v66/preload/preload.gd setup() adds them to the load-screen preload list, where they are loaded and kept.
- PLAY_SAFE: set "REACH_KILLWARM_V70=off". The line goes after VIEWGATE in PLAY_SAFE_40c89b29_v7e_plus_viewgate_killwarm.bat (sha a4280cbe).
- Gauge: tests/v70w9/kill_frames.gd -- --gauge. Headless has no load screen, so the gauge pumps the game's own preload the way desload does.
  - ON: KILLWARM PASS. The preload list grows from 26 to 34 paths, and 0 of the 11 are cold at the first kill.
  - Red (REACH_KILLWARM_V70=off): FAIL, 8 of 11 cold. The other 3 are already loaded by something else once preload runs.
  - Cloud kill frame, single run each, noisy: ON kill1 +0 45.9 ms (kill2 20.4); OFF kill1 +0 90.7 ms (kill2 51.6).
    That is not a PC number. Part of the first kill is still slower than the second, so C29's own COLD list says what is left.
- Gates on v7e + viewgate + W9 rows + killwarm: all GREEN:
  - register and docs: swreg, hdr, swdoc, dupkeys, gaugecov
  - code scans: growscan, exledger, rmflag, u5scan, deadcode, ticklint, offaudit, swcopy
  - env and bat: envgate (rebuilt with the v7e bat + SURVIVAL_JOIN), playsafe static 318
  - warnscan (0 new) and TICKLOAD-SCAN
  - swman row added by hand, as with viewgate.
- Diffs:
  - killwarm_on_v7e_viewgate_w9.diff (c5d09193)
  - COMBINED viewgate_w9rows_killwarm_on_v7e.diff (a4b0aa76), checked to apply clean on v7e. Use this one: viewgate is not in v7e.
