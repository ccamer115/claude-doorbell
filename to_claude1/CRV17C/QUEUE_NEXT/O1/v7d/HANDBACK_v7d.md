# O1 rebased onto v7d (08:39Z 15 Dec, cloud)
Base: v7d (40c89b29 + REVIEW_STACK_v7d_on_40c89b29.diff 76c7ad88). Switches: bodyguard_v70 (N8), dropcmp_v70 (N9), datalits_v70 (N11), all ON.
- Diff: O1_on_v7d.diff (sha 940291bf, 24 files: only O1's own files + swreg + the 5 generated docs). Clean-apply test: git archive v7d + apply = identical to the commit.
- Bat: PLAY_SAFE_40c89b29_v7d_O1.bat = the v7d bat + 4 lines (rem + 3 off lines), CRLF kept. The v7d bat itself is untouched.
- Rebase work: 3 hunks were hand-merged (director.gd and vehnet.gd preloads moved; world.gd tick loop was split by N30 into _host_tick_body, so the bodyguard skip and the 2 datalits sites went into the new places). swreg: 3 entries merged by key (parse+dump, round trip checked). pc_rows: 3 rows appended.
- One fix on top: datalits.gd now passes the literal env name "REACH_DATALITS_V70" to SwReadV70.flag, because v7d's playsafe_gate didn't find a reader for the composed name (RED before, GREEN after; same as fallguard/settingsmerge).
## Gates on v7d+O1 (all GREEN)
swreg, swdoc, hdr (0/290 stale), swman, exledger, covmap, gaugecov, comdrift, u5scan, growscan, dupkeys, respath, playsafe_gate (313 switches, 0 failing), lint_skip, ticklint, deadfiles.
## Gauges (Godot 4.7.2 headless, cloud rig)
- tests/v70bodyguard/run.sh: GAUGE GREEN (red arm: BODYGUARD FAIL bad=6, SCRIPT ERROR at world.gd:1622).
- tests/v70dropcmp/run.sh: GAUGE PASS (red arm: DROPCMP RESULT FAIL D-ABOVE N-BELOW N-ABOVE N-NULL).
- tests/v70datalits/run.sh: GREEN (red arm FAIL, 4 fails).
Not rerun here: the goldens (O1 on v7c changed no numbers: datalits carries the same values).
