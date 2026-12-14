# J-97 gun look: binds per Costa 16:18Z (2026-12-14T16:27:21Z, cloud, base fec5a422)
Diffs:
- binds/gunlook4_ON_plus_binds_on_fec5a422.diff: cumulative (flags ON + binds). git apply --check is clean on fec5a422.
- binds/gunlook_binds_on_top_of_gunlook4.diff: the incremental diff, for a stack that already has gunlook4_ON.

Files changed:
- data/v66/gunlook.json: the bind table (11 rows, a _why row per kind), plus the stale "EMPTY" text in the comments.
- fps/v66/gunlook/loader.gd: a header comment.
- tests/v66gunlook/probe_gunlook.gd: SHIP-INERT became SHIP-BOUND (11 rows).
- New tests/v66gunlook/g_binds.gd.

Table: ../BIND_TABLE.md (11 bound, and every other vehicle with its reason).
Checks:
- g_binds: PASS 6/6. It checks CRAFT, ROTARY (the spin node is a part on its own model), SALVO (its own muzzles, at least 4), RECOIL (main weapon is a cannon; never the Beetle or the Badger), COUNT 11 and LIVE.
- Reds for g_binds:
  - --control=off: LIVE FAIL.
  - --control=wide (binds everything): CRAFT, ROTARY, SALVO, RECOIL and COUNT FAIL.
- probe_gunlook ON: PASS (all rows).
- probe_gunlook with each switch off: its own rows FAIL (TRACERS 3, ROTARY 5, SALVO 6, RECOILFEEL 1). Logs are in binds/.
- Cloud cannot fire a real bound vehicle (its glbs are missing). That is the PC look row in BIND_TABLE.md.
