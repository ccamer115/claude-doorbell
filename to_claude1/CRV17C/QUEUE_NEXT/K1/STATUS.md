# K1 STATUS: DONE (test-only commit; 14 rows wait for a PC art run)
- Commit 0596c6f6 on 9ab53915 in /root/w/j4 (not pushed). It touches 8 files under tests/ only.
- Diff: K1_on_v7b_J4.diff, sha256 e348a26bff89481990015ce673a604ae50951836ff93d57918f435e6525811ab
- Triage: 53 distinct errors in the logs, plus 4 exposed while fixing. REAL BUG 0, STALE TEST 18 (7 rows, fixed), CLOUD-ONLY 39 (14 rows).
- Full tier after K1: RED 114 rows, 99 OK / 14 bad / 1 not run (before: 92 / 21 / 1). All 14 bad rows are CLOUD-ONLY and their gauges print PASS.
- Gates: swreg, growscan, dupkeys, exledger, respath, lint_skip and the tier selftest are all GREEN. v70hdr check is RED (210/228 stale), as it already was before K1 (no fps/v70 file touched).
- Owed (PC): a full tier run with the real art in the tree.
- PLAY_SAFE: no line (no switch added).
