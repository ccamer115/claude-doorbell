# objectives_v59 + rungpreset_v59: the walk check can't be judged in the cloud. They stay OFF with a dated PC row (Wed 16 Dec). (2026-12-14T17:47Z)
I ran the owed walk check with REACH_OBJECTIVES_V59=on and REACH_RUNGPRESET_V59=on on fec5a422 (logs/):
- test_rung --arm=DATA: RUNG4 PASS 7/7. Red --control=empty: FAIL 3 (the data side is sound).
- test_objectives --arm=GOAL: "0 Covenant squads, sent {}". The red --control=nogoal reads exactly the same, so the arm sees nothing. --arm=DESTROY: watchdog.
- test_rung --arm=LIVE: "0 UNSC in 0 squads". Every arm, including both-OFF, sees 0 soldiers.
So the Spirit boarding scenario spawns no soldiers in the cloud (missing ship and soldier art, no native .so), and the live question can't be answered here: are both objective rooms on the walking grid, and do the boarders reach a live objective?
Verdict: STAYS OFF. It is not in the 26 Dec desert demo (desert_nospirit_v70 removes the ship).
Deciding PC row (Wed 16 Dec):
  set REACH_OBJECTIVES_V59=on & set REACH_RUNGPRESET_V59=on
  godot --headless --fixed-fps 60 --path . --script res://tests/v59/mapb/test_objectives.gd -- --arm=GOAL   (then --arm=DESTROY, then --control=nogoal must FAIL)
  godot --headless --fixed-fps 60 --path . --script res://tests/v59/mapb/test_rung.gd -- --arm=LIVE
If all are green: flip both ON in data/v59/mapb.json, with PLAY_SAFE lines set "REACH_OBJECTIVES_V59=off" and set "REACH_RUNGPRESET_V59=off". If red: retire both after the demo.
