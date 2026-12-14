# V9 option A built and HELD: millishield_v70 (land only if Costa picks A)
Diff: millishield_v70_on_cdd5b0f4.diff (sha 00e39f2b; base MAIN cdd5b0f4 = fec5a422 + RED/in/MAIN_cdd5b0f4 diff; 7 files).
- data/v70/millishield.json (ON), fps/v70/millishield/millishield.gd (reader), swreg entries (switch + control arm).
- fps/v58/crew_v58.gd enclosed_hit: a Millipede (shadow) troop_* rider counts as enclosed -> the round wears the hull pool (as Scorpion/Wraith).
- fps/combat/damage.gd soldier_hit: a cabin rider of a standing Millipede takes nothing (blast already hits the hull via VehDmg.splash). Driver/gun seat exposed; wrecked hull = as before.
PLAY_SAFE: set REACH_MILLISHIELD_V70=off
Gauge tests/v70millishield/g_millishield.gd (run.sh; red: run.sh <godot> red): ON 4/4 PASS (gauge_on.txt). Reds: -- off M1+M2 FAIL, CONTROL=noround M1 FAIL, =noblast M2 FAIL (red_*.txt).
Gates on cdd5b0f4 + diff: swreg GREEN, dupkeys GREEN, rmflag PASS; warnscan adds 0 (8 base reds on cdd5b0f4 are not ours). Cloud rig: placeholder rifle + Elite/Grunt/Jackal glbs (gitignored art); the gauge pauses the stand-in rifle node unless REACH_MILLISHIELD_RIG=pc.
Frame cost: one has_meta check per soldier hit (not per frame); not measured.
Gap: friendly fire into the cabin is also stopped while the hull stands. LAN joiner claims on a cabin rider go through the same soldier_hit (host) so they are stopped too.
