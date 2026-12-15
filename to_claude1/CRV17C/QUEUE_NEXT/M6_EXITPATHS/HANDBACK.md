# M6 EXIT PATHS: DONE (Claude2 cloud, 15 Dec 05:55Z)
Crash/exit paths on a REAL two-process ENet pair (host + headless joiner, 127.0.0.1, SURVIVAL_JOIN.bat env). 2 fails found, both fixed ON with a red seen failing.

## Rows (all measured in the cloud)
| Path | Before | After | Red |
|---|---|---|---|
| Host quits while the joiner waits in the lobby | FAIL: joiner shows "lost the host while it loads: joining again (#1)", then "no answer ... still trying", retries a gone host (2 tries in 60 s, cap 20) and is never told the host closed | PASS: "the host closed the game" at once, early_rejoins 0, link closed (HOSTBYE: 1 link closed cleanly in 10 ms) | REACH_HOSTBYE_V70=off: FAIL (same as before) |
| Host quits 3 s after start (joiner still loading) | PASS (hostgone_v70 already) | PASS | - |
| Joiner Alt-Tab 30 s in play | PASS: Esc menu + soft hold, link up, snapshots kept coming (gap <= 67 ms), host body still 0.00 m, one Resume ends it, walk after = 13.5 m on host | same | REACH_FOCUSMENU_V70=off: HOLD/BACK/WALK FAIL |
| Host pilot killed in flight, joiner in a door seat (Falcon, ~27 m up) | craft falls OK (26.5 m), host pilot respawns; joiner riding it down then pressing E: FAIL "Exit blocked: no clear floor beside the craft" for good | PASS: gets out, on foot, my_seat -1 | REACH_EXITLIFT_V70=off: FAIL |
| Same, joiner bails 3 s after the pilot died (EP_BAIL=1) | PASS (pilotlost_v70) | PASS | - |
| Script errors after each event (EP-ERR, both machines) | 0 | 0 | - |

## Causes
- hostbye: the host's close sent only an ENet disconnect; before Start a drop means "host still loading" to EARLYJOIN, so the joiner retried.
  Fix: boot.shutdown -> HostByeV70.bye(session): existing REFUSE packet "the host closed the game" to every roster joiner, peer_disconnect_later, service <= 400 ms. No new packet type. Shutdown only.
- exitlift: the pilotless craft rests 0.2 m INTO the ground after the fall (0.1 m above on its pad). recovery.exit_pose sweeps a capsule from door (origin + 0.15 m): start capsule inside terrain tile (diag: start overlaps DesTile_48_46), all 4 doors + 36 ring spots blocked. Same on the host's copy, so not net-only. Pad exit works (control EP_PADEXIT=1).
  Fix: only when the sweep START is blocked, try once from 0.5 m higher. A clear start, or a block higher than 0.5 m (wall, hull), is unchanged. Exit presses only, no frame cost.

## Findings not fixed (listed)
- 26.5 m pilotless fall: rider and craft took 0 damage, crash manager did not treat it as a crash (no touchdown hurt). Fall speed not measured. Design call (Costa), not a cheap fix.
- After the host closes a started game the joiner's world keeps running alone with the message shown (existing design).
- PC row owed: does the real Falcon art also rest under the floor after a pilotless landing (cloud uses placeholder art)? exitlift is safe either way.

## Gates (tree /home/user/w/j60 = v7b + I5 + L3 + L7 + M6 commit b334cc1e)
swreg GREEN, dupkeys GREEN, playsafe_gate GREEN (256 switches, bat = v7d + 2 lines), warnscan GREEN, v70hdr written. v70 tier not run here (no ci/v70_tier.tsv in this v7b tree). Code diff applies clean on v7c (archive 11273cdc + REVIEW_STACK_v6v7c, git apply --check).

## Files
- M6_exitpaths_code.diff (no swreg), M6_exitpaths_full.diff, swreg_entry_hostbye_exitlift.json (insert by key: hostbye after hostgone_v70, exitlift alphabetical), PLAY_SAFE_add_M6.txt (after REACH_HOSTGONE_V70 line)
- Gauge: tests/v70exitpaths/ep_pair.sh <label> <port> EP_MODE=quitlobby|quitload|alttab|pilotdeath [EP_BAIL=1] [EP_PADEXIT=1]; exit 1 on any FAIL. ~3.5 min per run.
- logs/ (filtered EP lines per run)
