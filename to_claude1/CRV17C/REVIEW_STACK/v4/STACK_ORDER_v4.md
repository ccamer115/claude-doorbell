# REVIEW_STACK v4 = PC main e7219965 + v3 (d00250ba) + v4. Fiction: a video game.
Two diffs, same end tree:
- REVIEW_STACK_v4_on_v3.diff applies on e7219965 + v3.
- REVIEW_STACK_v3v4_on_e7219965.diff is v3 and v4 in one; `git apply --check` is clean on a plain e7219965.
Shas are in SHA256.txt. PLAY_SAFE: PLAY_SAFE_e7219965_full.bat (214 switches). It is the v3 bat with 8 new off lines (SQUADWATCH, TOKENNAME, RIDERLOS, SQUADRETURN, RECUTC, DRAWNBODY, HEADCLAIM; SURVADMIT was already there) and without 16 dead lines (C7 batdead: no code reads them; DBSLIDE/HOVERTRIM/TILTSAFE =off were folded 12 Dec, so those lines turned nothing off).

## Commits (frozen 21:53Z)
| commit | item (source sha8) |
|---|---|
| d95274de | Z3_beetlelines_survadmit_on_e7219965 (8d1300c0) |
| 82c1d93f | X4_tokenname_on_e7219965_v3 (7761797a) |
| a1985b11 | x3_deepscan_probe_on_e7219965 (8941ad85) |
| 57ac78d1 | Y6 squadwatch_v70 ON (965a0ba1; swreg entry seeded by key) |
| 24c5c8a0 | riderlos_v70_on_e7219965 (d1de721a) |
| 76df72a2 | U4_race_gauge_fix_on_e7219965 (37b87348) |
| ae9d73a4 | A4_gaugecov_on_REVIEW_STACK_v3 (386df4b4) |
| 9baaf8d9 | Revert "A4_gaugecov_on_REVIEW_STACK_v3 (386df4b4)" |
| e4e42dfc | A4 gaugecov gate (386df4b4) re-applied: swreg gauge/red fields merged BY KEY (plain apply fuzzed hunks into wrong entries on v3+v4) + fields for riderlos/squadwatch/survadmit/tokenname |
| a3f2ddb2 | A6 lenfuzz gauge, tests only (f7c58575) |
| c75e6b46 | Y7_netfuzz_tools_new_files (425cfb2e) |
| c19aedb4 | A8_recutc_v70_on_e7219965 (45240420) |
| 573c0f10 | A2 squadreturn_v70 ON (139a12a4, swreg seeded by key) + A3/Y10 test fixes (ddf4c54b; rockvar hunk already in, seatrace exit hand-merged after U4) + gaugecov fields recutc/squadreturn |
| 8956fdcd | B9 ship checklist doc + lint_skip no-dir exit 2 (a83eff9a) |
| ca3540d7 | B1 drawnbody_v70 ON (a6836c16) + B4/B6 desfarcache gauge, BOM fix (fac61634); swreg entries merged BY KEY; drawnbody gauge/red fields |
| c0ce9518 | B10 headclaim_v70 ON (980e3c0e; swreg entry by key + gauge/red); growscan: squadreturn _last prunes freed squads, rock_drawn/_warned baselined; hdr/swdoc refresh |
| 3626122a | B7_churn_tools_new_files (1542e7e3) |
| db269a62 | Z3_MON1_splits_on_e7219965 (43c781c9) |
| 84b0ac88 | C7_batdead_on_e7219965 (a085a23f) |
| 6a525d74 | C1_netquit_gauge_on_e7219965_v3 (edd6b43b) |
| 0153dfc1 | hdr/swdoc refresh for v4 bat (batdead) |
| 70da34e6 | growscan baseline: hidden_hits after the MON_1 split (cleared in brain.gd) |
| b656865b | netfuzz soak: explicit int (warnscan integer_division) |
| b3f36de3 | squad gauges at real terrain heights, tests only (48de325a) |

## Merges done here
- swreg hunks applied BY KEY, not by patch, for A4, B1, B4/B6, B10, Y6 and A2. Plain `git apply` of A4 fuzzed its gauge/red fields into neighbouring entries, which a gaugecov run caught. I reverted it and redid the merge from each item's own base.
- A3/Y10: its rockvar hunk was already in v3. The seatrace exit code was hand-merged after U4.
- squadreturn: its `_last` table, one entry per squad id, never shrank (growscan RED). It now drops freed squad ids once it reaches 32 entries. rock_drawn and drawnbody._warned are bounded by the rock kit (baseline rows).
- gauge/red swreg fields were added for the v4 switches riderlos, squadwatch, survadmit, tokenname, squadreturn, recutc, drawnbody and headclaim, so gaugecov passes 200/200.

## Not in v4 (reason)
- A8 bakclean (git rm of 76 .bak/.orig): held for Costa's OK; no deletes without it.
- W6 HELD ON rows: Tue 15 Dec PC rows.
- millishield: dropped (Z1 riderlos replaces it).
- C6A deadflags (24fadd4e): conflicts with C7 batdead in play_env.json, SURVIVAL_JOIN.bat and the switch doc. Rebase on v4 for v5. C6B (4 file deletes) held for OK.
