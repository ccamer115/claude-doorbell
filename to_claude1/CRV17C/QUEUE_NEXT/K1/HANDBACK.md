# K1 handback: triage of the 21 red v70 tier rows (on v7b + J4)

Fiction: a video game. Tree: /root/w/j4, base 9ab53915 (v7b b41d8750 + J4). K1 commit: 0596c6f6 (one commit, tests only).
Diff: K1_on_v7b_J4.diff (`git diff 9ab53915 HEAD --binary`). It touches 8 files, all under tests/ (checked with `grep '^diff --git'`).

## Summary
- I triaged 21 red rows. They had 53 distinct SCRIPT ERROR / Parse Error lines, counted once per file:line and message (TRIAGE.tsv).
  Fixing the stubs exposed 4 more, so TRIAGE.tsv has 57 lines.
  - **REAL BUG: 0.** I read the code behind every candidate. Each one fails only on a gauge stub, never on a real game object:
    - feel.gd:126, world.gd:769 and level_menu_v58.gd:202: the `bool(null)` constructor errors.
    - codec.gd:100.
    - nearbudget.gd:88 and crash/mgr.gd:598.
    - snapchunk.gd:161.
    - The real objects always declare the field these lines read (landed, crouched, merged, soldiers, parts), or have game/session set. TRIAGE.tsv gives the line in the code that proves each one.
  - **STALE TEST: 14 distinct errors in the logs, plus 4 that appeared after the fixes. They are in 7 rows:** camcast, desfarall, frozenfix, heli2once, inputkeep, joinhit, shellair.
  - **CLOUD-ONLY: 39 distinct errors in 14 rows:** aitells, basegunsnd, craftgunsnd, deathsnd, desert_nospirit, drivetop, engoff, engoffsand, fogdark, hawkfix, heatmap, hovernoboost, mothfx, tackey.
    - Every one is a load of a gitignored *.glb / *.png / *.scn that is missing from the cloud tree. The tracked `.import` makes `ResourceLoader.exists()` true, then `load()` returns null.
    - The rest are null nodes downstream of those loads, e.g. rifle.gd:96/294 after the rifle.glb load fails, and possession.gd:83 / seat_v58.gd:82 / demo.gd:663 after vehicle_v58.gd:197 fails.
    - In all 14 rows the gauge's own verdict is PASS. They are red only under the J4 strict rule.
- **Full tier after K1:** `GODOT=... python3 -I ci/v70_tier.py -j 4 --out /tmp/k1/full`
  - Result: **RED (114 rows, 99 OK, 14 bad, 1 not run)**.
  - Before K1 it was 92 OK / 21 bad / 1 not run (six_hold_v69, needs pc).
  - All 14 bad rows are the CLOUD-ONLY rows. Their errors are a subset of the TRIAGE keys: I re-deduped them and found 0 new keys.
  - Log: full_tier_after.log.

## Fixes (all STALE TEST: test fixtures only. No game code, data or switch was changed.)
Switch rule: these are gauge-fixture corrections, with no game behaviour to put behind an ON/OFF switch. So there is no data/v70 json, no swreg entry and **no PLAY_SAFE line (none added)**.
Failing-first evidence is the before → after logs (before_after.tsv). Each row went from FAIL under J4 to error-free, and every red control still FAILs.

| row | file | change (each field mirrors the real object, cited) | before (ON) | after (ON / red) |
|---|---|---|---|---|
| camcast_v70 | tests/v70camcast/ri_camcast.gd | STUB + `landed := false`, `flight_state := "flying"` (dropship/controller.gd:31/55; the only DROPSHIP-kind class) | 1743 SCRIPT ERROR, ON FAIL | 0 / 0; ON PASS, red `CAMCAST RESULT FAIL BOXED..., PLANE...` (same numbers as before) |
| desfarall_v70 | tests/v70desfarall/desfarall.gd | director stub + `soldiers := []` (merge02/director.gd, the only DesFar.steps caller) | 6, ON FAIL | 0 / 0; red `FAIL NEARJOIN WALKER` |
| frozenfix_v70 | tests/v70frozenfix/frozenfix.gd | joiner body stub + `crouched := false` (remote bodies are Infantry: world.gd:402, infantry/controller.gd:7). Also clears codec.gd:100 (downstream) | 30, ON FAIL | 0 / 0; red `FAIL HIGH` |
| heli2once_v70 | tests/v70heli2once/stub_game.gd, heli2once.gd | stub + `merged`, + `vehicle_tuning` (TunerStub) (demo.gd:76/47). The stub game is freed after counting, so no HUD frame (minimap/seatprompt) runs on a stub world. The gauge only reads setup() | 6, ON FAIL | 0 / 0; boxes 1 vs 2 (as before), red `FAIL` |
| inputkeep_v70 | tests/v70inputkeep/g_inputkeep.gd | the bare world.gd gets a stub game (player) and session (send), as world.setup(g, s) gives a real host. BODY + `crouched` | 36, ON FAIL | 0 / 0; same IK rows/stats; red `FAIL bad=1` |
| joinhit_v70 | tests/v70joinhit/g_joinhit.gd | `cw.game = jgame` (client_world.setup sets it). Also: claim seq runs on over the whole run (the real seq is `hits_out`, world.gd:1485). Without it, rows A2/A8 were refused as ff3mfix "replayed claim" (same seq + host ms) instead of by their own jh rule, once the error spam stopped slowing the rows | 176, ON FAIL | 0 / 0; ON PASS (A5 applied 3 of max 34, stable x3), red `FAIL legit_bad=5` |
| shellair_v70 | tests/v70shellair/shellair.gd | craft stub + parts, tuning, board_anchor, exit_candidates, occupied, inspection_frozen (controller.gd:20-34). The shots now run after `await physics_frame`: in the game a craft is destroyed inside a physics tick, and crash/mgr.gd's wreck rays need the space state | 18 (+54 more exposed), ON FAIL | 0 / 0; all rows identical; red (`REACH_SHELLAIR_CONTROL=nocraft`) `FAIL ["gate_on"]` |

Tier rerun of the 9 non-art rows (`--only ...`): 7 OK. aitells and deathsnd are still bad, as CLOUD-ONLY.

## Rows still red (cloud) and why
All 14 rows below are CLOUD-ONLY: missing gitignored art. Each gauge's own summary says PASS. On a tree with real art they should be OK.
- **aitells:** the gauge prints `AITELLS RESULT PASS`. 1 error: foefire_v58.gd:339, because grenade_plasma.glb is missing.
- **basegunsnd, craftgunsnd, deathsnd, desert_nospirit, drivetop, engoff, engoffsand, fogdark, hawkfix, heatmap, hovernoboost, mothfx, tackey:**
  - Each one boots the full demo, and every load of a vehicle / craft / gun / rifle / rover glb and every wfx01 texture fails.
  - Other missing assets: n07_b8 fx glbs, desert splat pngs, FTK kit, CTR_01, the Phantom lod20k and the craft .tscn ext_resources.

## PC rows owed
- Rerun the **full tier on the PC with the real art in the tree**: `GODOT=<exe> python3 -I ci/v70_tier.py -j 4 --out <dir>`.
- Expected result: the 14 CLOUD-ONLY rows go OK, or show a residual SCRIPT ERROR that is a real bug. Any such residual is NOT covered by this triage, so report it back.
- `six_hold_v69` (needs pc) stays a PC/LAN row.

## Gates (after the commit)
- swreg check: GREEN (1027 switches).
- growscan check: GREEN (163 in baseline, 0 new).
- dupkeys check: GREEN (158 groups, 0 red).
- exledger check: GREEN (511 entries, 0 flagged).
- respath check: GREEN (0 new).
- lint_skip: TESTSKIP PASS (0 rows).
- v70_tier --selftest: GREEN (9 fixtures).
- v70hdr check: RED (210 of 228 fps/v70 files stale). This was already red before K1: K1 touches no fps/v70 file and adds none. I did not run write mode, since it would rewrite 210 files outside this job's scope.

## Notes
- The tier tool's job flag is `-j N`, not `--jobs`. Its row filter is `--only a_v70,b_v70`.
- Tools I used for the triage (not committed): /tmp/k1tools/{errs,cause,triage,mk_triage}.py. Logs: /tmp/k1/before (the 21 rows at 9ab53915), /tmp/k1/full (the full tier after K1).
