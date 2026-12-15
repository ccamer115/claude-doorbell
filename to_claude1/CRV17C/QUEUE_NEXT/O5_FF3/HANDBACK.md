# O5 N45-N49 (FF3 thread, Claude2 cloud) - done 06:55Z 15 Dec

Base: v7c (plain 11273cdc + v6 + v7a/b/c). Tree /home/user/w/o2 (j60 repo worktree; v7c bb7efc89 + O2 + N48 6cc46cdd + N45 commit).
Diff: O5FF3_on_v7c.diff (sha cb859dbb; N48 tool + N45 switch; git apply --check clean on plain v7c, no O2 needed). .uid files excluded.
PLAY_SAFE: PLAY_SAFE_add_O5FF3.txt (1 line, CRLF). swreg: swreg_entry_skinjob.json (insert by key, after skinsoldier).

| N | Result | Switch / gate | Red seen failing |
|--|--|--|--|
| N45 workers | crowd CPU skin (crowd.gd _skin_cpu) runs on WorkerThreadPool chunks, main-thread join. 12k-vertex stand-in body: 14.6 ms -> 6.3 ms a capture (4 cloud cores), mesh byte-identical. | skinjob_v70 ON, gauge tests/v70skinjob (SJ1 identical, SJ2 pool ran, SJ3 faster); tier row added | yes: REACH_SKINJOB_V70=off / -- red -> SJ2 FAIL, rc 1 |
| N46 tacidle | already met: closed map gathers at contact_hz 2 (Bastion thread: 20 books in 600 ticks). No change. | - | - |
| N47 soldierpool | measured, no change: ~0.8 ms + 27 nodes per cov_grunt spawn (Bastion probe), but survival troops step out one at a time over unload_s 8 s (ship_pilot unload), so no wave-frame spike; pooling would need a full Soldier reset (73 vars, brain, ids/random streams the goldens pin). | - | - |
| N48 bigtext | report tool tools/v70/bigtext/bigtext.py (selftest PASS); 2 text files over 10 MB (floor_kerel.json 29.7 MB, pelican77_skin.tscn 12.1 MB); LFS lines proposed only, Costa decides. History scan = PC row. | report only | selftest red |
| N49 verify split | NOT shipped, scoped: verify.sh is 12,587 lines / 206 sections; 144 tools/tests open or grep it as text (10 read the whole file, incl. SPLITGATE which swaps the SECTIONS BEGIN/END block). A split breaks them unless each learns the split, and byte-identical output needs a PC full run (hours). Plan below. | - | - |

N49 plan (for a PC-run day): keep ci/verify.sh as the runner (head + phase machinery + tail); move SECTIONS BEGIN..END (lines 2365-11522) to ci/verify_sections.sh, sourced at the same spot; teach the 10 whole-file readers (tools/v42_splitgate.sh, v42_redlist_gauge.sh, v37_touch_control.sh, verify_py_control.sh, v53/v54_b13_set.py, v58_core_one_control.py, tests/v64/proof/fight_inv.gd, tools/v59/banshee1/run_hangar_neighbours.py) to read both; then compare a full verify log before/after on the PC.

Checks (cloud): swreg GREEN; playsafe_gate GREEN (287, base 6cc46cdd); warnscan GREEN; tier skinjob OK (on rc 0, red rc 1); crowd gauges mergecap/soldraw/reapcap PASS on.
Measured vs guessed: N45 timing is a stand-in body (24 bones, 4 influences); a real skinsoldier body's vertex count is a guess, so the PC owes one row: crowd capture ms on/off in the desert (frame rule).
Note on M6 (stack thread 06:23Z): hostbye red both-off form is fine with me; retiring one of hostbye/autorejoin is a design call for Costa.
