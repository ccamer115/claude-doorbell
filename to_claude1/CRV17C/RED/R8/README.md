# R8 c2-banshee: Moth fold (MOTH_V68), code only. Claude2 cloud, 14 Dec 2026. Fiction: a video game.

## Verdict: CLOSED-already-landed (the fold) + DONE (2 bugs the gauge found on 3b73c817, fixed behind switches, default ON)
The MOTH_V68 fold is on main and has been since before 8d973774 (RR-F1, 12 Dec, folded jetstall + nodouble/onegee/craftstall and banshee_nohandover into plain code):
data/v68/nohandover.json and data/v66/names/names_v1.json are byte-identical to MOTH_V68 (bbe5ee44, 92ecd251); bfflight.json and jetstall.gd hold
the MOTH switches in a later form (falcon/hawk stall rows added); tests/v68moth/ is on main. Nothing left to fold.

Running the Moth gauge on PC main 3b73c817 (cloud lab, tests/v68moth/gauge_moth.gd --lab) found 2 FAILs that were PASS on 9 Dec:

1. **Hover speed ran to 175 m/s (cap 55).** Cause: vtolmomentum_v66 (#92) caps the over-top drag at 6 m/s2; the light hover (Moth, space Moth, jets in
   HOVER) tilted ~43 deg pushes ~10 m/s2 forward from step_light AND a second tilt push from engines.gd _hover_post (the heavy hover already drops
   that one), so nothing held the top. Fix **lightcap_v70**: above hover top the tilt thrust (both pushes) adds no speed along the travel, faded over
   10% of the top: the rule hoverweight.gd already uses for heavy hover. Removes thrust only, no brake, no assist; speed carried out of FLIGHT still
   coasts down (#92 kept).
2. **5 g jolt right after Z (z0 arm, 60 Hz 5.16 g, 30 Hz 3.22 g).** Cause: while ZKEEP2 bends the HOVER-exit travel onto the nose, s4fix.gd
   zkeep2_after re-reads airspeed as |velocity|, and jetstall's velocity = path x speed + DOWN x sink, so the stall sink is counted again every tick
   (the double count jetstall_nodouble_v68 fixed came back through ZKEEP2). With jetkeep_v70 the kept path was the hover's climb (straight up), so
   plane_speed flipped 1.2/0.5/1.2 m/s each tick; with jetkeep off it gained ~12 m/s2 extra. Fix **zkeepsink_v70**: the re-read leaves the sink out.
   Also the z0 arm pressed Z while the hover still climbed +6.9 m/s ("Z at 0 m/s" was not met); the gauge now waits hands-off (max 4 s) for
   |vy| < 0.5 first, and a new **zclimb** arm presses Z mid-climb on purpose to catch fix 2.

## Files
- R8_lightcap_zkeepsink_on_3b73c817.diff (sha256 4f950f4f..., `git apply --check` clean on 3b73c817; 9 files, no stray paths):
  data/v70/lightcap.json, data/v70/zkeepsink.json (both flags true), fps/v70/lightcap/lightcap.gd(+uid), fps/v70/zkeepsink/zkeepsink.gd,
  fps/vehicles/flight_hover.gd (trim + light_top helper), fps/v66/enginedmg/engines.gd (1 line), fps/v67/s4fix/s4fix.gd (2 lines),
  tests/v68moth/gauge_moth.gd (hover-cap bar, settle before Z, zclimb arm).
- PLAY_SAFE.bat lines: `set REACH_LIGHTCAP_V70=off` and `set REACH_ZKEEPSINK_V70=off`
- logs/ (MOTHFLY/VELTRACE lines only)

## Checks run (measured, Linux headless Godot 4.7.2, cloud lab = real controller on flat ground, no art)
| run | result |
|---|---|
| 3b73c817 as is, all arms 60+30 Hz | FAIL: zspeed hover top 174.8 m/s; z0 5.16 g / 3.22 g |
| both fixes ON, all 5 arms, 60+30 Hz (r8_FINAL_on) | **PASS 10/10**: hover top 58.9 m/s both rates; z0 0.97/0.98 g (9 Dec: 0.97); zclimb max plane_speed step 0.052/0.104 m/s a tick (bar 0.196/0.392), 0 flips; drop40 1.00 g |
| RED both off (r8_FINAL_red_both_off) | FAIL: zspeed 174.8/181.1 m/s; zclimb FAIL both rates |
| RED lightcap off only | zspeed FAIL 174.8 m/s |
| RED zkeepsink off, jetkeep on / off | zclimb FAIL: step 0.436 m/s + 7 flips (60 Hz), 0.496 + 3 (30 Hz) / step 0.470, 0.609 |
| zkeepsink on, jetkeep off | zclimb PASS (fix holds either way) |
| veltrace vt_entry sabre / longsword, vt_latent sabre (jetkeep's own gauge) | PASS 34.1 / 34.6 deg kept, latent clean |
| tests/v66vtolkeep/probe_vtolkeep.gd (#92 KEEP) | cloud can't judge: "not seated" on unpatched 3b73c817 too. PC row. |
Guessed, not measured: frame cost (two dot products a hover tick; no PC frame row needed, but listed). Desert not run (lab only).

## PC rows owed (desert, real art; ROWS_MOTH.md ids where they exist)
1. mo01/mo02 equivalent on 3b73c817 + this diff: `gauge_moth.gd -- --craft=banshee --hz=60,30` (now 5 arms incl. zclimb) Rim ON: expect PASS 10/10.
2. Reds: `REACH_LIGHTCAP_V70=off` -> zspeed FAIL (~175 m/s); `REACH_ZKEEPSINK_V70=off` -> zclimb FAIL.
3. mo08 game-wide drop40 (sabre, seraph, longsword, space_banshee) + mo10 gauge_dive.gd: expect unchanged PASS.
4. tests/v66vtolkeep/probe_vtolkeep.gd --craft=banshee --speed=90 and pelican: KEEP/COAST must still PASS (#92).
5. mo12-14 names probe (unchanged; the rename is on main).
6. Feel (Costa, optional): Moth in hover now tops out ~59 m/s nose-down instead of running away; Z from a climbing hover no longer shudders.
