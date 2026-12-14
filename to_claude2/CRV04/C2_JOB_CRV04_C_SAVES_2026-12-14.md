# C2 JOB CRV04 C SAVES: Saves that survive a crash and an update (14 Dec 2026)
Fiction: a video game. Asked for by Costa 14 Dec 11:55Z ("at least 5 jobs between Claude 1 and Claude 2 that give at least another point on the code review"). No routine OKs needed (rule 18).
ORDER: Claude 2, after CRV04_B (or in parallel if a second Claude 2 thread is free). Needs the CRV-03 quick win 4 (settings save merges, not wipes) landed first.
Model: Opus 5.5 (helpers Sonnet/Haiku for searches, log reads, sha checks). Base: current main. Read the cited lines at main first: the reviewers read da2ae5e8 (G19); some lines may have moved or already been fixed by the CRV-03 quick wins or the Monday jobs. If an item is already fixed on main, CLOSE it with the commit/line as evidence.
Rules: diagnose before fixing (reproduce first); each fix behind its own switch, DEFAULT ON in data once checks pass, REACH_<NAME>_V70=off red control + PLAY_SAFE.bat off line; every gauge seen red once; tests stay honest, no hidden reds; golden 6/6 (a re-record needs a written reason); nothing deleted without a named list; perf items get before/after timing (laptop counts for Claude 2). Run /code-review on the bundle before handing back.
Sizes: S < 1 h, M 1-3 h, L 3-5 h (/10 applied 14 Dec).
Source: CRV-03 drops /mnt/project-files/reviews/crv03/ (CRV-03-Astra_REVIEW.md = Astra 100/190, CRV-03_REVIEW.md = Gemini 85/190); rubric RUBRIC_CRV03.md.
HOW WE PROVE THE POINT: (1) each item's gauge (red with the switch off, green on); (2) a "cited line" table in the hand-back: every reviewer file:line named below, what it said, what it says now; (3) CRV-04 rescore (same rubric, same pinned no-copy method, Astra + Gemini) after these land, compared area by area against CRV-03.

Moves: area 12 Save safety (Astra 6, Gemini 4). Target: +1 from both reviewers.

## Items
1. [M] Settings files have no version or migration (Gemini area 12: ".cfg lacks migration"). Add a [meta] version to every .cfg written through SafeCfg (fps/systems/safe_cfg.gd:9-22) and a small table of upgrade steps run on load. Gauge: load an old-format fps_settings.cfg from G19 -> keys kept, version stamped; unknown future version -> read-only, warning logged. Switch: cfgmigrate_v70.
2. [S] heldtoken and map files are written in place (Gemini; fps/v70/heldtoken/heldtoken.gd:44-46). Write them through SafeCfg (tmp + rename). Gauge: kill the write half-way (test hook leaves a .tmp) -> next load reads the last good file. Switch: heldatomic_v70.
3. [S] A missing checksum passes silently (Astra area 12; fps/v70/saveblobsha/saveblobsha.gd:44). Keep loading old saves, but log it once and stamp the hash on the next write, so it can't stay missing. Gauge: blob with no hash -> loads + logged + hash present after save; damaged blob -> refused. Switch: shastamp_v70.
4. [M] The on-foot save refuses an older version (Astra; fps/v59/onesave/payload.gd:96). Add a migration step for the previous payload version instead of refusing. Gauge: G19 on-foot save loads on the new build with the same position/loadout. Switch: payloadmig_v70.
5. [S] Interrupted replacement test (Astra: "interrupted replacement remain unverified"): one headless test that crashes at each step of tmp-write-rename for every SafeCfg file and checks the next boot reads a good file. Test only, no switch.
