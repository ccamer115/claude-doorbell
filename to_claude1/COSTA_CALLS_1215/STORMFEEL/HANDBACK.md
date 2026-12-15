---
id: STORMFEEL (COSTA_CALLS_1215 part 1, stormfeel_v70)
from: Claude2
status: DONE
finished_utc: 2026-12-15 ~02:40Z
machine: cloud
weekly_usage: not readable from a cloud thread (coordinator fills in)
laptop_health: na (cloud)
---
# stormfeel_v70 built and ON: storm air for flying craft, shake/sand/static/sound, low-height ALT flash; gauge GREEN, reds fail, gates GREEN

## What was done (numbers measured vs guessed)
- **Storm air (flying craft only, FLIGHT mode).** Crosswind 7 m/s at full storm, side gusts 3-8 s apart (measured 3.04..7.99 s over 69 gusts),
  drops and lifts 5-20 m (measured 5.4..19.6 m; 26 drops / 14 lifts), thrust +-10 % (measured max 10.0 %). Big gusts (mag > 0.6) cued 0.5 s
  ahead (15 of 15 cued). All from the storm's own seed (data desstorm_seed) + the craft id: no new net messages. Same seed = same forces in two
  processes (fingerprint 334eb0bd... identical).
- Model: the air moves the hull (velocity + w(t) for the move, removed after), so stall flight keeps its own airspeed, nose and stall: nose turned
  0.00 deg, airspeed difference 0.3 % (Drawbridge) / 0.4 % (Sabre), stall flight contacts 0/0. The stall climb rows still pass in the storm
  (stalled at 49.6 s, 4,057 storm ticks). No assists added.
- Weight: lighter craft move more (Moth 22.6 m vs Drawbridge 12.6 m vs gigas 9.9 m on the same gust). **Mass table is GUESSED** (tonnes, data
  stormfeel.json mass_t); please correct if the PC has real masses.
- Landed, parked, landing, takeoff, touching or crawling craft: untouched (measured 0 pushes, 0.0 m moved parked 2 s).
- Ground vehicles: sight and sound only. 0 pushes, hull 400/400 after 3 s.
- Feel layer (fps/v70/stormfeel/feel.gd, made on seat-taking only): roll shake + small slide, big-gust jolt, sand streaks on the glass along the
  wind with a clear spot round the reticle, static flashes on near lightning, storm bed sound, faint sway in clear air. Shake slider: [ and ]
  (0..2 in 0.25 steps), F10 hides the feel layer, env REACH_STORMFEEL_SHAKE.
- **Reticle stays on the true gun line:** shake is roll about the view axis + offsets, the view direction turned 0.0000 deg (measured), real
  gusts move the craft and so the aim.
- AGL: the HUD ALT was already AGL (one ray down). New: ALT digits flash red under 50 m AGL above 1/3 top speed (2 Hz), faster (5 Hz) with a
  tone when also sinking > 4 m/s. Warning only.
- Sounds: approved list only (lib:SNS24-0026 bed pitched 0.55, -0468 jolt, -0062 static, -0063 warn tone). **No wind recording is on the
  approved list**, so these are stand-ins; Costa's pick wanted (see Questions).

## Where it is
/mnt/project-files/COSTA_CALLS_1215/STORMFEEL/
- stormfeel_v70_on_11273cdc_v6.diff (sha256 1d1c835bf33feb13..., 18 files, +1486/-10; git apply --check clean on 11273cdc + REVIEW_STACK v6)
- PLAY_SAFE_11273cdc_v6_stormfeel.bat (sha256 834a4e60d77ef5c8...) = v6 bat + `set "REACH_STORMFEEL_V70=off"`
- STORMFEEL_before_after_720p.mp4 (sha256 30c1f41c7779560b..., 33 s, 1.3 MB, before / after / low-height ALT flash) + STORMFEEL_stills.jpg
- logs/ (gauge_run.txt + every gate log)

## Checks run (reds that failed on purpose)
tests/v70stormfeel/run.sh: STORMFEEL-RUN GREEN (unit, same x2 processes, fly Drawbridge, fly oldmodel, fly Sabre, landed, ground, reticle, climb).
Reds, each seen FAIL: REACH_STORMFEEL_V70=off (FLY-PUSHED/DRIFT/UPDOWN), unseeded (SAME-SEEDED), noweight, noagl, nocontact, landed, groundpush,
yawshake (RETICLE-TRUE 2.12 deg).
Gates GREEN: swreg, hdr, swdoc, playsafe (--dataonly hitfill_v70, pre-existing), rmflag, sound (0 unapproved), dupkeys, growscan, u5scan,
gaugecov, deadcode, comdrift, exledger, batdead, covmap, perspath, warnscan (0 new).

## Ready to fold in on the PC?
1. git apply stormfeel_v70_on_11273cdc_v6.diff on 11273cdc + v6 (or on v7 via the stack thread).
2. Use the PLAY_SAFE bat above (one added line).
3. PC rows owed: golden 6/6 (boot_world should not move: the feel node is made on seat-taking, not at boot); a frame-time row flying in a full
   storm; a LAN row (joiner flies in the storm: same air, no messages); listen to the sound picks.

## Costa said
"Build it" (15 Dec ~01:27Z, via Claude1).

## Questions / blockers (max 3)
1. Hover mode gets no storm push today (FLIGHT mode only). Should hover craft (Drawbridge, Trebuchet...) be pushed too? Star: yes, at half strength.
2. Wind sound: nothing on the approved list is wind. Pick one approved file, or keep the drone stand-in.
3. Mass table is guessed; real per-craft masses would replace it.

## Proposed next job
Cockpit aim for the Drawbridge/Trebuchet (already taken in this thread, v7).
