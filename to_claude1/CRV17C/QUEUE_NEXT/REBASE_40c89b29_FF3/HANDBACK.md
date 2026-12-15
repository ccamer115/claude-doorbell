# M6 + O2 + O5(FF3) rebased onto PC main 40c89b29 (Claude2 cloud, FF3 thread, 07:30Z 15 Dec)

Tree /home/user/w/m40 (j60 repo worktree: 1ce1f3c8 = 11273cdc + MAIN_11273cdc_to_40c89b29.diff, sha256 checked; then M6, O2, O5 commits).
Diff: M6_O2_O5_on_40c89b29.diff (sha 68683abe, 47 files, .uid excluded; git apply --check clean on plain 40c89b29).
PLAY_SAFE: PLAY_SAFE_add_FF3_on_40c89b29.txt (8 lines, CRLF; none were in PLAY_SAFE_40c89b29_PC.bat).
swreg: the 8 entries (hostbye, exitlift, playerid, rings, pumpbudget, blastlos, loglevel, skinjob) are inside the diff, merged by key into the 40c89b29 swreg (the only conflict was swreg.json; resolved by key, not by hunk).

Changes vs the v7c deliveries: ep_pair.gd now calls pilotlost.rider_free only if it exists (the stack thread's v7d guard; rider_free is not on main), and its helper's parameter is renamed (warnscan).
Checks on 40c89b29: swreg GREEN; playsafe_gate GREEN (291 switches, base 1ce1f3c8); v70 tier 6/6 OK (blastlos, playerid, rings, pumpbudget, skinjob, loglevel: on rc 0, red rc 1);
real pairs ep_pair quitlobby PASS (told "the host closed the game" at 0.0 s, 0 rejoins) and pilotdeath PASS (EP-PILOT-RIDER: out on foot 45 s after the pilot died; 0 SCRIPT ERROR both sides).
warnscan: RED 8 new, of which mine 1 (fixed); the other 7 are on main 40c89b29 already (tests/v70farmarine/fm_probe.gd x3, fm_time.gd x2, v70joltab/des_phys.gd, v70spacetick/probe_skipped.gd).
hostbye red on 40c89b29: autorejoin_v70 IS on main, so (as the stack found on v7d) hostbye off alone still passes; both off FAILS EP-QUITLOBBY (2 early rejoins, never told), run 07:50Z. swreg red text now says the both-off form.
