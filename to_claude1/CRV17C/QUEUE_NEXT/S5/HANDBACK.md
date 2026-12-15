# S5 (refill 29): L6 joiner spikes, reproduced, spike 1 fixed (firstspread_v70 ON), physics spike attributed (15 Dec ~08:50Z, Claude2 cloud)

Base: PC main 40c89b29 (tree /root/w/m40 tag base_40c89b29, branch s5 commit 2c631e74). Not stacked on v7d: the diff touches firstshot.gd (12 lines) and new files only, so it should apply on v7d with at most a swreg/docs merge by key.

## Rig (new, tests only)
- tests/v70s5/pair_fresh.sh: host (six_hold.gd, SIX_N=2) on cores 0-1 + ONE fresh headless joiner (L6's ri_fresh.gd) on its own cores (S5_JCORES, default 2), 127.0.0.1. Env after the port goes to the joiner; S5_JARGS adds joiner args (e.g. --verbose).
- tests/v70l6/ri_fresh.gd (L6 probe, here with S5 additions): each spike now carries psteps (physics steps in that frame), pstep_max_ms, pscript_ms (all _physics_process callbacks, timed with a last-priority marker node tests/v70l6/_pmark.gd) and pserver_ms (everything after the scripts until the next step / frame). "S5P long step" lines print any step over 80 ms with static memory before/after. S5_GDBAT=<s> writes the joiner pid to /tmp/s5/gdb.pid at welcome+s (for gdb sampling).

## Spike 1 (L6: 1,118 ms "firstshot serve"): FIXED
- Measured: the long frame is ONE in-line load: assets/v68/pelmerge/pelican77_merged_fps.tscn = 1,032 ms (its pelican77_skin.tscn is a 12 MB TEXT scene; parse ~1.0 s alone, measured standalone too). Every other firstshot load was a cache hit (<1 ms). Spreading the loads one per frame did NOT help (one load is the whole cost), so that first attempt was dropped.
- Fix firstspread_v70 (ON): on a LAN JOINER only (Net loader is_client()), firstshot's serve path sends its loads to worker threads (the windowed client's path) and makes B8 carriers and wreck spares one a frame. Host / dedicated server unchanged (keeps in-line loads: the v5 SIGSEGV fix).
- Gauge tests/v70s5/g_firstspread.sh (real pair, ~2.5 min): PASS = FIRSTSHOT over >2 frames and no frame 0-3 s after the welcome with >= 600 ms of process.
  - ON: PASS, 56 frames, worst process 130.5 ms. exit 0.
  - red (--red = REACH_FIRSTSPREAD_V70=off): FAIL, 2 frames, worst process 1,362.9 ms. exit 1.
  - Wall worst frame after the welcome (joiner on 2 cores): off 1,401 ms -> on 452 ms (the 452 is spike 3 below).
- Note: on a ONE-core joiner (taskset -c 2) threads can't overlap, so the gain mostly vanishes there; real machines have cores.
- Players: a windowed joiner already loads these behind the load screen on threads; this matters for bots, soak rigs and desload-off joiners. A packed export converts the text skin to binary, so PC packed numbers will be smaller. PC row: none required (frame cost only goes down); optional: convert pelican77_skin.tscn to .scn (asset owner call).

## Spike 2 (L6: "physics 338 ms after a body arrives"): attributed, NOT fixed
- Physics catch-up? No: the 250-450 ms physics frames are ONE step (psteps 1).
- Terrain tiles? No: 1 tile built in that frame, 3.7-4.1 ms.
- At +0.4 s (body arrival): scripts ~40-75 ms, then ~110-165 ms after the scripts (+90 MB).
- At +3.6 s (the L6 spike 3 pair, +296 MB then -259 MB): scripts 8-15 ms; 370-1,430 ms after the scripts, i.e. in engine code between the last _physics_process and the next step (message flush is 0 ms, so: physics step, physics timers/tweens, transform-notification flush, delete queue, or next sync/flush_queries).
- Ruled out by measurement: the physics engine (same +296 MB and time with GodotPhysics3D via override.cfg), Area/body_entered callbacks (no connected signals there), the Amalgam soldier proxies (skipped nids >= 100: unchanged), groundstep splat loading (4.5 ms, cloud has no splat png), boostfx (just loaded nearby).
- gdb samples of the main thread during it: mostly malloc/free of small blocks (680 B) in engine code; the official binary is stripped, so no names.
- PC row owed (S5-PC1): run `GODOT=<exe> tests/v70s5/pair_fresh.sh pc 7851` on the PC and read the S5P lines; if it is still there, attribute with the Godot profiler (debugger "Physics" + "Script functions") or a debug-symbol build around welcome+3.6 s. Also PC row S5-PC2: groundstep.gd _load() reads two 3000x3000 splat images at the first footstep/landing (cloud can't time it: no splat pngs).

## Files (here)
- S5_firstspread_on_40c89b29.diff (sha256 4c8a93f8): firstspread switch + firstshot hook + swreg entry + swdoc/hdr + tests/v70s5 + tests/v70l6 (L6 probe with S5 fields; L6 itself was a tests-only diff, not on main).
- PLAY_SAFE_lines.bat (047c18ac): `set "REACH_FIRSTSPREAD_V70=off"`. PLAY_SAFE_40c89b29_O5_S5.bat (b85adbc7) = the O5 40c bat + that line (used for the gates).
- gauge_on_fresh.txt.gz, gauge_red_fresh.txt.gz: the joiner logs of the PASS and the red.

## Gates (40c89b29 + S5)
swreg GREEN + selftest PASS, rmflag PASS, dupkeys GREEN, swdoc GREEN, hdr GREEN (261), covmap GREEN (293), growscan GREEN, u5scan GREEN, deadcode PASS, exledger GREEN (515), deadfiles GREEN, ticklint GREEN, playsafe_gate GREEN (284, run alone). Import: 0 script errors.

Frame rule: frame numbers above (before/after on the cloud pair); the change only moves work off the main thread.
