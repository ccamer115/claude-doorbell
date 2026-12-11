# PC rows: strike_v69 v1 (thread "Build the strike designator", 10 Dec 2026). Fiction: a video game.
Package: claude-doorbell branch claude/project-thread-cxiezf, folder strike-v69/strike_v69_v1/ (also /mnt/project-files/strike-v69/strike_v69_v1/ and the zip beside it).
Logic is green on the Linux runner (ROWS_CLOUD_2026-12-10.txt: unit 7/7, in-game 22/22). The PC rows confirm on the real tree and add the timing rows.
Quiet PC (check load + Astra processes first), watchdog 900 s a row (HUNG past it). Switch stays OFF in the file; rows set REACH_STRIKE_V69=on.

1. `python -I tools\patch_strike_v69.py <src> --check`  -> "all 4 edits have an anchor that matches once" (demo.gd x2, req\cfg.gd, req\req.gd)
2. `python -I tools\patch_strike_v69.py <src>`, then the godot import pass (only uplink.png is new; no .gdextension, extension_list.cfg unchanged)
3. Logic rows (same as cloud; JSON in rows_cloud_unit.json / rows_cloud_game.json), last line `STRIKE-<ARM>: PASS|FAIL`:
   - `godot --headless --path <src> -s res://tests/v69strike/unit.gd` -> PASS; `-- --control=unitred|nodrift|nogate|nocool|free|leak` -> FAIL
   - Under the V68/V69 PLAY bat env + REACH_STRIKE_V69=on: `-s res://tests/v69strike/game.gd -- --arm=key|hold|drift|credits|uplink|ff|beetle|noise` -> PASS;
     `--arm=off` with the switch off -> PASS. Reds (REACH_STRIKE_CONTROL): key/gunfires, hold/nohold, drift/nodrift, credits/free, credits/nocool,
     uplink/nogate, ff/noff, beetle/immune, noise/nonoise, off/leak -> FAIL.
   - Windowed once (not headless) with REACH_STRIKE_FX=on unset: `--arm=hold` and `--arm=uplink` (the real CFX blasts draw) -> PASS, no SCRIPT ERROR.
4. TIMING (new, the flip gate):
   - STRIKE-PERF: desert 200-soldier fight row (des_skirmish / profrow), REACH_STRIKE_V69=on + REACH_STRIKE_AUTOFIRE=40:missile,70:lance (strikes land
     on the middle of the Amalgam). Same hold with the switch OFF as the control arm, plus the V66final/S3 control (bench drift rule). Bar: median frame
     time within the perf gate (hold above the last-good line), p95 not worse than the off arm by more than 5 %.
   - STRIKE-FIRSTHIT: the frame-time max in the 2 s around the first missile impact and the first lance impact vs the off arm. Over 50 ms = hitch:
     report it; the fix is a CFX prewarm (firstshot_v67 style), not part of v1.
   - AIBUDGET rerun (tests/v63/aibudget, Kerel ship fight) with the switch on vs off: no change expected (the node idles when nothing is called).
5. Then Costa plays it (V70 candidate): key 3, scope, wheel, 3 s hold, salvo, buy the Uplink at the terminal, lance, DANGER CLOSE. Numbers are his to tune.
