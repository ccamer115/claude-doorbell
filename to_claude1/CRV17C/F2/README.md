# CRV17C F2: loadgate_v70 (the desert load screen waits for real completion; the cap becomes a stall fallback). Fiction: a video game.
Claude2, cloud, 13 Dec ~18:15Z. Godot 4.7.2 Linux headless. Nothing pushed. Patch `F2_loadgate_v70_on_8d973774.diff` applies clean on 8d973774; no CRV17 / CRV17B / CRV17C patch touches desload.gd (no overlap).
Switch **loadgate_v70**: default ON in `data/v70/loadgate.json` (stall_s 20, hard_cap_s 600); env `REACH_LOADGATE_V70=off` wins (PLAY_SAFE.bat: `set REACH_LOADGATE_V70=off`). Reader `fps/v70/loadgate/loadgate.gd`. OFF = the old code path exactly.

## Diagnosis (finding confirmed, with a measured case)
`fps/v66/desert/desload.gd:74` lifts the screen when everything is done for 30 frames OR when `waited > cap_ms` (desload_cap_s = 120 s), whatever is still warming.
Measured in the cloud's windowed runs (sync to_claude2/BATCH2/death_01/results, llvmpipe): every run lifted at 120.4-121.7 s with `deswarm false, wfxwarm false`; in A_flash.log WFXWARM finished at 220.6 s. So ~100 s of play ran with the warm shots still drawing and WFXWARM's muted sound bus still muted (it unmutes at done). On the PC (34c log) the screen lifts "done" at 53.1 s, so the cap only bites on slow machines, which is exactly where the warm-up matters most.

## Fix
Past the cap, while the switch is on, the screen stays up as long as the warm-ups are still moving, and lifts when:
- nothing has moved for stall_s (20 s): a hung warm-up never traps the player (reason `cap: stalled N s`), or
- hard_cap_s (600 s) is reached (reason `cap: hard 600 s`).
"Moving" = the progress signature changes: DesWarm queue and live sizes, WFXWARM log lines and kept materials, each wait's done flag, the number of waits seen done. Before the cap, and whenever everything is done, nothing changes (same 30-frame calm rule). Reason strings still start with "cap" for anything that parses them.
Limit: the preload / warmsweep / firstshot pumps show up only through their done flags; if one of them works silently past the cap for more than 20 s, the old behaviour (lift) applies 20 s later than before.
Side effect: windowed cloud runs (Xvfb, llvmpipe) now wait for WFXWARM (~220 s instead of 120 s) unless they set REACH_LOADGATE_V70=off. Headless runs have no load screen (DesLoad.on() is false) and are unchanged.

## Gauge `tests/v70loadgate/loadgate.gd` (measured)
Real desload.gd `_process`, stand-in screen / game / DesWarm, cap 1.5 s, stall 1.0 s, hard 5.0 s, 60 fps. Env for the run: REACH_PRELOAD_V66=off REACH_WARMSWEEP_V66=off REACH_FIRSTSHOT_V67=off REACH_WFXWARM_V66=off (so the stand-in DesWarm is the only wait).
| Row | ON (env unset) | red (REACH_LOADGATE_V70=off) |
|---|---|---|
| EARLY warm-up ends at 0.5 s | done at 1.01 s, PASS | done at 1.00 s, PASS |
| PROGRESS warm-up moves until 4.0 s | done at 4.48 s, PASS | **cap at 1.52 s, FAIL** |
| STALL stops moving at 0.8 s, never ends | cap: stalled 1.0 s at 2.53 s, PASS | cap at 1.52 s, PASS (fallback) |
| HARD moves forever | cap: hard at 5.02 s, PASS | **cap at 1.52 s, FAIL** |
ON `LOADGATE RESULT PASS rows=4` exit 0; OFF `LOADGATE RESULT FAIL rows=4 PROGRESS HARD` exit 1. Also checked: the signature reads WFXWARM's static log_lines/mats (changes 0 -> 1 when one line and one material are added).

## Not run
A real windowed desert boot with the switch on (cloud Xvfb ~9 min, or the PC): expect `DESLOAD lifted after ~220 s (done ...)` in the cloud and no change on the PC (53 s, done).
