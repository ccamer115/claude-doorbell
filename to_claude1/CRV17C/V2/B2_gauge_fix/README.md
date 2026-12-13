# B2 respawn gauge, LOCAL row: start far from the base and check "really respawned" (test-only, optional hardening)

Delivered 13 Dec 2026 19:37Z (cloud). The diff is test-only (`tests/v70respawnsync/ri_respawnsync.gd`) and sits on top of v3 + main 895bbfae.

## Correction first
My V2 (b) report said B2's LOCAL row fails on v3+main because main moved the base respawn spot. **That was wrong.**
- **Real cause:** my cloud tree still had the flat stand-in desert height files (`data/v67/desertrim/*.r16`). This is the known trap: stand-in heights break the B2 pair, and they must be moved aside for net pair rows.
- **Without them, the original gauge PASSES on v3+main:** LOCAL died 750.9 m from the base spot, and the result is PASS (logs/original_gauge_no_r16_PASS.txt).
- **V2 (b) is fine too:** with respawnproof ON, the B2 pair PASSES, LOCAL and HOSTKILL both (V2_b/logs/b2_pair_respawnproof_on_PASS.txt). The earlier "FAIL in both arms" logs were stand-in runs; they are renamed `*_INVALID.txt`.

## What this diff still adds (it makes the row robust to where the hangar start and the base spot sit)
- **Far start:** before the LOCAL row, the host puts the joiner's copy `FAR_M` = 300 m from BaseRespawn.target on the big test floor. The joiner follows by its reconcile, so the row always dies far from the base. Before, it relied on the hangar start happening to be 750 m away; with stand-in heights the start was 2.5 m from the spot.
- **"Really respawned" replaces "moved more than 8 m":** the joiner's game put it within `SPOT_M` = 3 m (xz) of BaseRespawn.target, and that is at least `MIN_MOVE_M` = 50 m from where it died. The other checks are unchanged: deaths +1, no snap-back after 3 s, and the host's copy within 2 m.

## Runs (cloud, real 2-process ENet pair)
| run | LOCAL | HOSTKILL | result |
|---|---|---|---|
| fixed gauge, respawnsync ON | OK: died 300 m out, respawned on the base spot (304 m), no snap-back, host copy 0.00 m | OK | **PASS** |
| fixed gauge, red `run_pair.sh off` (respawnsync off) | **FAIL**: snapped back to the death spot (0.0 m from it, on the base spot false) | OK | **FAIL** (seen failing) |
| original gauge, no stand-in heights | OK (750.9 m) | OK | PASS |
| original gauge, stand-in heights present | FAIL (2.5 m) | OK | FAIL (environment, not code) |

## Applies
- Clean on v3+main, and on v3+main + V2 (b).
- It conflicts on the cut test tree with M4: M4 rewrote this test. If wanted on Monday, re-apply the two hunks (the `#far` handler and the LOCAL check) by hand after M4.

## Files
- B2_gauge_LOCAL_far_start.diff
- logs/
- SHA256.txt
