# R3_13 (refill R13) c2-banshee Moth fold (MOTH_V68): re-check on main fec5a422 (cloud, 15:53 Z 14 Dec 2026). Fiction: a video game. Nothing pushed.

## Verdict: CLOSED-already-landed
- The MOTH_V68 fold is on fec5a422 (as on 3b73c817: data/v68/nohandover.json sha256 bbe5ee44..., data/v66/names/names_v1.json 92ecd251..., byte-identical to MOTH_V68; tests/v68moth/ present).
- R8's two follow-up fixes **are already in fec5a422**: R8_lightcap_zkeepsink_on_3b73c817.diff (sha256 4f950f4f...) does NOT forward-apply on fec5a422
  ("already exists" / "patch does not apply") because `git apply --check -R` is clean: all 9 files landed in commit fec5a422
  (data/v70/lightcap.json + zkeepsink.json both true, fps/v70/lightcap/lightcap.gd(+uid), fps/v70/zkeepsink/zkeepsink.gd, flight_hover.gd, engines.gd, s4fix.gd, tests/v68moth/gauge_moth.gd; 153 insertions, 3 deletions, = the diff).
  So nothing to fold or apply. (The brief said all diffs apply on fec5a422; for this one "applies" = already applied.)

## Proof (existing, RED R8 on 3b73c817)
/mnt/project-files/CRV17C/RED/R8/README.md, STATUS.md, R8_lightcap_zkeepsink_on_3b73c817.diff, logs/r8_FINAL_on.log, logs/r8_FINAL_red_both_off.log.

## Re-run on fec5a422 as is (cloud lab, Godot 4.7.2 headless; `tests/v68moth/gauge_moth.gd -- --lab --hz=60,30`; logs R3_13/logs/)
- ON: `MOTHFLY: PASS (switches jetstall_v66 true, jetstall_nodouble_v68 true, banshee_nohandover_v68 true; 10 bars)`, exit 0.
  hover top 58.9 m/s both rates; z0 0.97 / 0.98 g; zclimb max step 0.052 / 0.104 m/s a tick, 0 flips; drop40 1.00 g. Same numbers as R8 on 3b73c817.
- RED REACH_LIGHTCAP_V70=off REACH_ZKEEPSINK_V70=off: `MOTHFLY: FAIL`, exit 1: zspeed FAIL 174.8 / 181.1 m/s; zclimb FAIL step 0.436 + 7 flips (60 Hz), 0.496 + 3 flips (30 Hz).

PLAY_SAFE (lines already owed by R8, switches on main): `set REACH_LIGHTCAP_V70=off`, `set REACH_ZKEEPSINK_V70=off`

## PC owed (unchanged from R8 README, desert + real art)
1. `gauge_moth.gd -- --craft=banshee --hz=60,30` on the Rim: expect PASS 10/10. 2. Reds: LIGHTCAP off -> zspeed FAIL ~175 m/s; ZKEEPSINK off -> zclimb FAIL.
3. mo08 drop40 game-wide + mo10 gauge_dive.gd unchanged PASS. 4. probe_vtolkeep.gd --craft=banshee --speed=90 and pelican KEEP/COAST PASS (#92; cloud can't seat).
5. mo12-14 names probe. 6. Optional Costa feel: Moth hover tops ~59 m/s; Z from a climbing hover no shudder.
