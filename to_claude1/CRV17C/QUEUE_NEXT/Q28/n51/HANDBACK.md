# Q28 G19 n51 DONE: trebmissile_v70 ON, the Trebuchet's missiles fire as a slow arcing salvo with big plumes, big blasts and approved sounds; damage unchanged (16:40Z 14 Dec, cloud). Fiction: a video game. Nothing pushed.
Costa 16:20Z (QUEUE_NEXT/in/COSTA_HOURTWO_TREBMISSILE.md): damage stays; feel of "a barrage from a heavy artillery launcher: slow and arcing, powerful engines,
great effects, great explosions and sounds". Feel reference only, no copied design.

## What changes (Trebuchet E2 bay missiles only; the Drawbridge's roof pair and the old drum craft are untouched, gauge TM-ONLY)
- SALVO: one RMB pull ripples 6 rounds (bay pairs L1/R1, L2/R2, L3/R3, 0.16 s apart). Cooldown 3.5 s x 6/2 = 10.5 s, so rounds per minute,
  damage per round (160), splash (7 m) and damage per minute are exactly the old ones (gauge: 12 rounds in 20.9 s ON and OFF).
- ARC: scripted (no physics) arc to the SAME landing point the old straight ray found; apex = 0.16 x distance (8..140 m, +-20 % per round so
  the salvo fans), 170 m/s along it (old: straight 260 m/s). Damage lands on arrival, as before.
- PLUME: the n50 look (exhaust cone, puff trail, path streak) scaled up: flame x1.8, light 3.5 / 20 m, 160 puffs over 3 s.
- IMPACT: the CFX-01 explosion kit (the crash explosion standard: fireball lobes, light, flare, shake) at 30 m, on top of the old impact.
- SOUND: 3D voices, approved picks only via approvedsnd_v70's map: launch = "RTS missile" row (SNS24-0088), impact = "hull destroyed" row
  (SNS24-0146, Medium realistic explosion 15). Nothing generated. Not heard in the cloud (the approved wav files are not in the cloud tree).
- Numbers are Claude's (data/v70/trebmissile.json); Costa tunes.

## Files
TREBMISSILE_on_fec5a422_after_n50.diff (8 files, sha256 d2db2fac...). APPLY AFTER n50 (Q28/n50/DBMISSILEFX_on_fec5a422.diff): it also carries
the n50 follow-ups (dbmissilefx build() split so the Trebuchet can wear the look with dbmissilefx off; leave_trail works on any built trail;
warm_nodes warms it for either switch; the n50 gauge's WARM arm accounts for that). New: fps/v70/trebmissile/trebmissile.gd, data/v70/trebmissile.json,
tests/v70trebmissile/g_trebmissile.gd + film_trebmissile.gd; hooks in fps/v66/vulghost/vulguns.gd (preload, hatch hold, salvo branch +
_bay_round helper, dress, arc, launch sound, Runner arc pose, _land blast, net_ghost dress + arc so LAN copies match); swreg entry.

## Checks (cloud, Godot 4.7.2, clean worktree fec5a422 + n50)
- Gauge tests/v70trebmissile/g_trebmissile.gd drives the REAL vulguns tick / Runner / _land on a stand-in body with the E2 sockets' six bay muzzles:
  ON PASS 8/8 (SALVO 12 rounds = old 12, first second 6; ARC rise 56.7 m, nose along path; SLOW 1.81 s vs 1.14 s for 295 m; DAMAGE 160/7 m/3.5 s,
  every round lands on its ray point; PLUME; BLAST 12 blasts + 24 sounds for 12 rounds; ONLY; WIRE).
- RED REACH_TREBMISSILE_V70=off: FAIL 5 rows (SALVO pair, ARC 0 m, SLOW, PLUME, BLAST 0).
- n50 gauge still ON PASS 5/5; REACH_DBMISSILEFX_V70=off FAIL 3 rows (4 with both off).
- golden boot_world ON vs off: byte-identical, and equal to the base dump.
- Film n51_trebmissile_now_vs_new.mp4 (1280x720, 30 fps, 11 s, normal speed, 0.3 MB): top = directly behind the shooter, bottom = side;
  left NOW, right NEW. Cloud stand-in: real E2 mesh UNTEXTURED (grey), flat sand, software renderer (lavapipe), so the CFX fireball lobes read
  faint and the flare dominates; silent. Frames grid n51_frames_grid.jpg.
- PC row owed: TREBMISSILE-FILM (first PC slot Tue 15 Dec): real desert, real E2 skin, with sound, chase + behind views; listen check on the two
  approved picks.

## FINDING (old code, not changed)
vulguns.gd _bays(): "(lr[0] as Array).has(null)" does not catch missing bay nodes (find_child's typed null is not == null in has()), so a
model with the E2 sockets file but without the bay nodes gets bays = [nulls] and errors on RMB. Only matters for a non-E2 model while E2 is on.

## PLAY_SAFE
set "REACH_TREBMISSILE_V70=off"
