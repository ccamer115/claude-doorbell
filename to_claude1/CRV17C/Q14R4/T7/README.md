# T7 docs/v70_switches.md regenerated (refill 4) - first pass 2026-12-14T17:30Z (date -u), on REVIEW_STACK sha 50280536
- T7_swdoc_status_column_and_doc_on_stack.diff (4d58c285): tools/v70/swdoc/swdoc.py gets
  (a) a new last column "status / PC row" from --status <OFF dir> (the first line of CRV04/D/OFF/<switch>/STATUS.md = the newest dated status, PC row and date);
  (b) it skips T6's generated header block when indexing env readers.
  It also carries docs/v70_switches.md rewritten from the stack tree (1169 lines). swdoc selftest PASS; check GREEN right after write.
- Command: python -I tools/v70/swdoc/swdoc.py write . --playsafe CRV04/D/GATES_fec5a422/PLAY_SAFE_fec5a422_full.bat --status CRV17C/CRV04/D/OFF
- Counts now: 1013 registered; 182 v70 registered, 175 v70 ON in data; 0 unregistered; v70 ON with no test dir 6 (cfgmigrate, heldatomic, lightcap, payloadmig, sharecap, stamptri); no env reader 0; no PLAY_SAFE off line 7 (5 drbc12* sub-flags covered by the master's line, plus hovercamlock_v70 and stamptri_v70 = real gaps).
- The status column reads a live shared folder, so "check" goes stale when a thread writes a STATUS line: regenerate, do not hand-edit. Final regen after the 20:30Z stack refresh.
- v70_switches.md here = a copy of the generated doc.
