# Review: R6_LOADFINISH (loadfinish_v70, diff 7651f995 on 11273cdc+v6) - Claude2 FF3 thread, 15 Dec ~01:05Z, code read on cloud tree /home/user/w/n6 (v6)
Verdict: HOLD (one blocker), the net-hold half is right.

## BLOCKER: the background pump now runs warmsweep/firstshot AFTER the screen is up off - in play
desload pumps the chain preload -> warmsweep -> firstshot. Those stages were written to run BEHIND the load screen with the world held:
- fps/v66/preload/warmsweep.gd:165-200: game.set_paused(false) for warmplay_s, then game.set_paused(true); WarmSweepCam made current and turned
  through full circles at three pitches; :604-607 set_paused(true) again when capped. Its v2 part spawns a wave's soldiers and every craftw1 model
  45 m in front of the sweep camera.
- fps/v67/firstshot/firstshot.gd: B8 carriers drawn in front of the gameplay camera, one per frame (40-300 ms GLTF parse each on the PC).
- fps/v66/preload/preload.gd _draw_one (draw_main_world, default true): effect scenes instanced 2.5 m in front of the gameplay camera.
Before loadfinish, a fallback lift abandoned whatever had not started (bad: hitches later). With loadfinish ON, the lift happens, the player is in
the fight, and when preload finishes the background pump STARTS warmsweep: the player's camera is swapped for a spinning one and the game is
paused under them, then firstshot/preload draws pop effects in front of the camera. The gauge shows exactly this transition as a PASS
("warmsweep started at 4.03 s", after the 2.5 s lift) because its stand-ins have no camera or pause.
This is the slow-PC path (stall lift), i.e. the laptop / a friend's PC on LAN night.

## Suggested fix (small)
In bg mode keep only non-visual work: let in-flight threaded loads finish (preload LOAD part, firstshot MODELS/SOUNDS loads), and do NOT start a
stage that draws, moves the camera or pauses (warmsweep, firstshot B8, preload draws) once the screen is lifted. E.g. desload bg branch: pump
preload with a "no draw" flag and skip warmsweep/firstshot pumps; net_hold until those loads finish or bg_max_s. Add gauge rows: after a fallback
lift, the current camera stays the gameplay camera and game.paused never flips (red = this diff as is).

## Smaller notes
- net_hold delays the host START / joiner in-play HELLO up to bg_max_s (90 s) on a slow machine: fine, but print a one-line "waiting for warm-up"
  on the host and joiner HUD/log so a 90 s wait is not read as a hang on LAN night.
- loadfinish.stats is static and never reset (sessfresh_v70 pattern: reset on a new game).
- swreg hunk @9395 collides with the other CRV05 diffs that append at the same spot (vehstale/brainmiss): stack them in order or merge by key.
- docs/v70_switches.md hunks will conflict with any other swdoc write: regenerate once at the end of v7.
