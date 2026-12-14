# OFF row g5rifles_v68: turned ON in data (14 Dec 14:46Z, cloud, base PC main fec5a422)
Rule: Costa 14:07Z "nothing ships OFF". G5 rifle look LOCKED by Costa 7 Dec 14:54Z.

## Change
- data/v68/g5rifles.json: "g5rifles_v68": true (was false). Data only.
- Diff: g5rifles_v68_ON_on_fec5a422.diff (sha256 ba496495...), 1 file, `git apply --check` clean on fec5a422.
- Effect: assault rifle loads assets/official/FPS/guns/frontier_G5/gun_ar_frontier_G5.glb; battle rifle unchanged (R3).

## Checks (measured, cloud)
- Gauge tests/v68g5rifles/probe_g5switch.gd -- --expect=g5, data ON, with the G5 files from /mnt/project-files/RIFLE_G5/RIFLE_G5_files.zip copied into the scratch tree:
  - assault_rifle: PASS (reads G5 path, loads PackedScene, has Grip, Muzzle, SightEye).
  - battle_rifle: FAIL only because gun_br_R3.glb is not in the cloud tree (path is the correct R3 path). Cloud artifact.
  - log probe_on.log
- RED: REACH_G5RIFLES_V68=off, same probe: switch false, assault rifle reads R3 path -> FAIL as wanted. log probe_red_envoff.log
- Put-back already registered: tests/operational/test_old_model.gd:266 (force_v66/reset).

## PLAY_SAFE
- Line: set "REACH_G5RIFLES_V68=off"
- MISSING from R2B/PLAY_SAFE_MONDAYSTACK2_plus_36.bat (0 hits). Add it in the next bat cut.

## PC row owed
- probe_g5switch.gd --expect=g5 on the PC tree (both rows PASS with real R3 BR glb), plus one look in first person (sights line up).
- G5 files must be in the PC tree (RIFLE_G5/APPLY.md); if they are not, the ON arm falls back badly: check before the cut.
