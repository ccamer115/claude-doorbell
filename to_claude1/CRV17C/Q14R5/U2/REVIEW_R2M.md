# U2 add-on: R2M survival answers (diff d6dbe4e1) reviewed on the full refresh tree. Mon Dec 14 18:36:07 UTC 2026. Fiction: a video game.
Tree: /root/w/t1 branch u2 (stack + whole 18:20Z refresh queue incl. growcap MERGED + U2 01/02) + R2M diff. Applies clean (after FALLGUARD).
Verdict: NO BUG; no fix diff.

| Hunk | Verdict |
|---|---|
| surv.gd doc(): survr2m.prep before _apply_difficulty | SAFE: runs once on the parsed doc (doc() caches); off and off = the doc untouched. Switch envs are read at first doc() (same as every surv value). |
| prep pool: values.ship.pool 4 -> 6 | SAFE: the pools are built from sh.get("pool") after doc(); host boot log shows 6 Spirits. Perf: +80 nodes, PC SURV-PEAK row owed by its author. |
| prep legend: values.difficulty.legend laid in | SAFE and live (not inert): legend.loadouts reach ship_pilot.launch via surv.val("loadouts"); aidiff level() reads surv.difficulty, so the AI legend tier follows. Pick is env REACH_SURVIVAL_DIFFICULTY=legend only (no menu pick yet, same as Hard; stated in its HANDBACK). |
| soldier_ceiling 128 | NOTE: a gauge-only number (wavesane H7); the game enforces no 128 cap, matching Costa's Q3 "no per-player cap cut". |
| growcap x R2M on surv.gd | SAFE: both hunks apply on the combined tree; wavesane ON = 0 hard fails (logs/r2m_wavesane_ON_full_tree.txt). |
| wave_schedule golden | MEASURED: g_waves ON vs OFF byte-identical on this tree (the plan does not read the pool). |
| wavesane exit code | SAFE: red mode exits 0 only when the red failed as it must (line 172), the ON mode exits 1 on any hard fail. |
| red --red=legend | FAILS as it must on the full tree (H5 legend resolved to standard). |

Space removals and the growcap merge were reviewed in REVIEW_U2.md (rows 2-4, 10-15); the ledger fix for the space flags is U2/01.
