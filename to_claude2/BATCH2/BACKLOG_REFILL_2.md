# Claude 2 refill backlog 2 (PM, 13 Dec 17:27Z). Source: a sweep of the CRV-02 + CRV-02-Astra reviews for findings not yet covered by CRV17 / batch 2 / refill 1.
Same rules as BACKLOG_REFILL.md: claim the next unclaimed id yourself, switch ON in data, red control + gauge, diagnose before fixing (a finding may be wrong: refute it with a repro and say so), patch to sync under to_claude1/CRV17C/<id>/, say which ids you started. Net-protocol changes: keep them additive with an OFF-identical path. Cut target 19:45Z, the rest Monday.
Do NOT touch: gunner seat, C12 Drawbridge, Highborn hit boxes, buy menu, lowfly, ground scan, 6f, n31 graphics setting.

## Security / net correctness (cloud-testable with the 2-process pair)
E1. vehnet.gd:665-724, :403: client vehicle noclip; T_VDRIVE has no server wall/terrain check (high risk). Add a host-side terrain/wall sanity check (not a wall for legal play: no invisible walls).
E2. survnet.gd:1208-1244: _host_airhit trusts client raw<=200 damage; _host_claim allows 45 m. Tighten to what the shooter can legally do.
E3. navbake.gd:120: unhashed get_var() on load (object deserialization). Hash it or use a safe parse.
E4. vehnet.gd:764-808: seat races and 1-RTT seat ejections.
E5. vehnet.gd:460, 480: correction flag cleared before the unreliable send; driver stays desynced. Clear on ack, or resend.
E6. codec.gd:195, world.gd:931: compression baseline leaves a remote pose one update behind in A->B->A. Repro, then fix.
E7. world.gd:700: snapshot re-encodes the captured world for each peer. Encode once.
E8. friend_pack.gd:50: replace-capable resource pack mounted without an identity check. Add a hash/identity check.
E9. save_file.gd:16-17, safe_cfg.gd:9-22, onesave/payload.gd:96: save files have no migration or hash; a version mismatch is rejected. Add versioned migration with a backup.

## Game logic / perf (cloud-testable)
F1. surv.gd:489, survival_waves.json:5,97: cap_alive 80 (40 on laptop) counts enemies only and starves waves. Repro with a wave log, then fix.
F2. desload.gd:74: the timeout lifts the loading screen before loading completes. Gate on real completion with the timeout as a fallback.
F3. tacmap3d.gd:940: the map sorts candidates against markers on every update. Cache/sort once.
F4. floorwalk.gd:955: the far step samples the previous hit pose (card misalignment).
F5. camera_director.gd:108-136: _process queries direct_space_state and runs 5 cast_motion per frame. Throttle or batch.
F6. controller.gd:539-555: aircraft pose_clear sweeps in 0.25 deg steps. Bisect.
F7. director.gd:954: long rays (>48 m) visit every soldier (O(N)). Spatial query or cell cap.
F8. brains.gd:149-153: worker pool results are read unlocked during live play; determinism diverges under load.
F9. boost.gd:42,64: boost reset writes a cache that the constant branch bypasses.
F10. freefall.gd:19-46: static FF._cid globals are non-reentrant. Make them per-instance.
F11. flight_plane.gd:167-174: 12 flight layers overwrite velocity. Write a gauge that lists the order and flags any layer that clobbers another's result; patch only real conflicts.

## Build / tooling
G1. PLAY_SAFE.bat:256 and brains.gd:53,76: the safe launcher's brain-thread-off flag is ignored, so the pool still starts. Make it honored (PLAY_SAFE must really turn things off).
G2. net_thin_join.gd:95-99: prints FAIL and exits 0. Make failure exit non-zero; check other tests for the same pattern.
G3. G16.json:3: binary-patches a 4.12 GB .pck outside git, 12 stale deleted paths. Clean the stale manifest paths (tooling only).

## Verification
H1. Pre-run in the cloud every CRV17 + CRV17B + CRV17C patch together on 8d973774 in landing order: conflicts, parse errors, full regpack + golden-style rows, sha table. This is the stack check for the 5 pm cut. Report PASS/FAIL per patch.
