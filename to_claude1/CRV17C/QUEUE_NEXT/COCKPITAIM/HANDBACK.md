---
id: COCKPITAIM (Costa 15 Dec 02:06Z via Claude1; note CRV17C/QUEUE_NEXT/in/COSTA_COCKPIT_AIM_0206Z.md), target v7
from: Claude2
status: DONE
finished_utc: 2026-12-15 ~03:05Z
machine: cloud
weekly_usage: not readable from a cloud thread (coordinator fills in)
laptop_health: na (cloud)
---
# cockpitaim_v70 ON: in hover the Drawbridge/Trebuchet cockpit view is fixed to the hull, so the reticle is the nose line and lands on what you point at

## Diagnosis (measured, cloud, real desert boot, tests/v70cockpitaim/diag probe; logs/diag_*.txt)
- Reticle and gun ray were consistent: the one reticle (hudimp) is the screen centre for these craft (they are not fighters, so there is no aim_v58 or
  plate cross), and the guns/missiles aim along the camera's centre ray (craftguns._aim for Drawbridge roof missiles, vulguns._aim for the Trebuchet
  launchers). Off by 0 px. The centre ray never hit the craft's own bodies.
- The bug is the cockpit CAMERA in HOVER. aim_v58.drive built it as Basis.from_euler(look_pitch x 0.75, look_yaw), which is the heading only. With
  hovercamlock_v70 (mouse Y does nothing in hover) look_pitch is 0, so the cockpit view stayed level whatever the nose did. Measured: nose -4.5 / -12.0 /
  -19.6 deg, cockpit camera 0.0 every time; aim point 1,500 m (horizon, no hit). Nothing below the horizon could ever sit under the reticle, so every
  missile went to the horizon. Third person was fine (its fixed 12 deg down look puts the centre on the ground 104-164 m ahead).
- Pre-existing extra: Alt free look did nothing in the hover cockpit view (0.0 deg swing). FLIGHT-mode cockpit was already fixed to the hull.

## The fix (fps/v70/cockpitaim/cockpitaim.gd + 2 lines in fps/v58/aim_v58.gd)
- On: in hover the cockpit eye uses the hull's own basis, like FLIGHT mode and a real pilot's eye. W/S tilt the nose and the reticle with it (Costa's
  hover scheme, no mouse Y). Alt free look swings the cockpit view (director orbit/pitch, as in third person). With hovercamlock off, mouse Y pitch
  still adds on top. Camera only: flight, guns, missiles, third person untouched. No assists.
- Consistent with stormfeel: the reticle stays on the true gun line.
- Off (REACH_COCKPITAIM_V70=off): the level hover cockpit view as before.

## Where it is
/mnt/project-files/CRV17C/QUEUE_NEXT/COCKPITAIM/
- cockpitaim_v70_on_v7a_stormfeel.diff (sha256 bb601de36f1427dd..., 8 files, +451/-6). Base = 11273cdc + v6 + v7a + stormfeel (1d1c835b).
  git apply --check is clean on plain v7a too, except swreg.json/docs (merge by key: 2 entries cockpitaim_v70 + REACH_COCKPITAIM_CONTROL; then swdoc write).
- PLAY_SAFE_11273cdc_v7_cockpitaim.bat (sha256 8d1bb9c8aac20e67...) = the v7 bat + `set "REACH_COCKPITAIM_V70=off"` after NEARBUDGET.
- COCKPITAIM_before_after_720p.mp4 (sha256 193d7f91c322526c..., 10.5 s, 0.25 MB) + COCKPITAIM_stills.jpg. Cloud rig: C12 Drawbridge
  (REACH_DRBC12_V69=on, its art is in the cloud; the D77 art is not), flat stand-in ground, orange stand-in target, no sound. Same real input in
  both halves: hold W until the nose points at the target, then LMB. Before: the reticle stays on the horizon. After: the reticle sits on the target.
- logs/ (gauge_run.txt, gates, diagnosis probe + output).

## Checks run (reds that failed on purpose)
tests/v70cockpitaim/run.sh: COCKPITAIM-RUN GREEN.
- Drawbridge: THIRD (camera -12.0 deg as before, hook ran 0 frames), FOLLOWS (nose -23.6, view -23.4, reticle ray 0.22 deg off the nose), HIT
  (target 120 m along the nose: reticle on it, aim point on its face, the round line from the nose point hits it), ALT (33.5 deg swing, hull 0.0).
- Trebuchet: the same rows PASS (nose -20.1, view -19.9).
- Reds: REACH_COCKPITAIM_V70=off FAIL FOLLOWS,HIT,ALT (view 0.0 deg, aim point 1,406 m from the target); REACH_COCKPITAIM_CONTROL=level FAIL
  FOLLOWS,HIT,ALT.
- Gates on v7a + stormfeel + cockpitaim: swreg, hdr, swdoc, playsafe (240 switches, GREEN), rmflag, sound, dupkeys, growscan, u5scan, gaugecov,
  deadcode, comdrift, perspath, covmap, exledger, warnscan (0 new) GREEN. batdead RED on REACH_NEARBUDGET_V70 only: that line is
  already in the v7 bat with no reader in v7a, so it isn't this diff's.
- Limit: the cloud has no missile-rack art, so no real missile was fired in the gauge. HIT checks the reticle, the guns' aim point and the round's line
  instead. The gauge also checks real missiles when they fire (the PC row).

## Ready to fold in on the PC?
1. Apply after stormfeel in v7b (or on v7a with the swreg/docs merge above).
2. Use the bat line above.
3. PC row: tests/v70cockpitaim/run.sh with the real Drawbridge (D77) and Trebuchet E2 art. Real missiles fire, and HIT then also requires every missile
   to land on the target. Costa plays it: hover, cockpit view (V), W onto a target, LMB.

## Costa said
"when I'm flying in the drawbridge or the trebuchet and I'm looking in cockpit view, I can't aim the reticle to shoot the missiles and stuff" (02:06Z 15 Dec, via Claude1).

## Questions / blockers (max 3)
1. In the hover cockpit the view now rolls with the hull (A/D roll), as a real cockpit does. If Costa wants the horizon kept level while rolling (pitch +
   heading only), that's a one-line change.

## Proposed next job
None from this thread. The stormfeel open questions (hover push, wind sound, masses) are in COSTA_CALLS_1215/STORMFEEL/HANDBACK.md.
