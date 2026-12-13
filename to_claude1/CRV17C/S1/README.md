# CRV17C S1: fly-in start options C and D, ready to flip (Check B pick). Claude2 cloud, 13 Dec ~19:05Z. Fiction: a video game.

## How to flip in under a minute
Add ONE line to the bat you start (PLAY.bat, SURVIVAL_HOST.bat), above the line that starts the game, then start the game:
- `set "REACH_FLYIN_START=A"` = today's start: 8.15 km out, 7,000 m up, nose -20. The aimed dive reaches base in ~38.5 s.
- `set "REACH_FLYIN_START=C"` = **★ C**: 3.5 km out, 7,000 m up, nose -45. Base in ~27.5 s, and the pad comes out of the fog at ~16 s.
- `set "REACH_FLYIN_START=D"` = D: 4 km out, 2,500 m over the ground, nose -30. Base in ~17.6 s, and the ground shows from the start.
No line = what the data says. Diff C makes C the default and diff D makes D the default. Delete the line to go back to the data default. Only the host's bat matters: joiners get no fly-in.
PLAY_SAFE note: PLAY_SAFE.bat already sets `REACH_FLYIN_V69=off` (the old cutscene), so this line does nothing there. If you want PLAY_SAFE to keep today's fly-in start, add `set "REACH_FLYIN_START=A"`.

## Files
- `S1_flyinstart_C_on_v3_and_main.diff`: the default is C.
- `S1_flyinstart_D_on_v3_and_main.diff`: the default is D.
- The two diffs differ in exactly one data line (`"start_option"`). Apply one of them, not both.
- Each diff touches 3 files, +~95 lines, most of it the gauge:
  - data/v69/flyin.json: `values.start_option`, plus a `start_options` table holding C and D.
  - fps/v69/flyin/loader.gd: about 12 lines. value() returns the picked option's numbers first, and start_option() reads the env, then the data.
  - The new gauge tests/v70flyinstart/flyinstart.gd.
- flyin.gd itself is not touched. Option A uses exactly the v1.2 values.
- Not quite "data only": a one-line flip needs the reader to know the env, which is the 12 loader lines.
- **Applies clean** (`git apply --check`) on bare 8d973774, on main 895bbfae, and on 8d973774 + 895bbfae + I5 v3. Neither main 895bbfae nor v3 touches these two files.
- **Not checked on main be98dcaf**: that tree isn't in the cloud. If be98dcaf changed flyin.json or loader.gd, use `git apply --3way`.

## Checks (logs/; cloud, flat ground, no art; the aimed pilot = W + boost, nose on the line to the pad at most -60 deg, level out under 600 m)
| run | start used | aimed dive at the base | verdict |
|---|---|---|---|
| data default C (diff C) | 3,500 m, 7,000 m | 27.4 s (want <= 32) | PASS |
| env D | 4,000 m, 2,500 m | 17.6 s (want <= 22) | PASS |
| env A (today's start) | 8,150 m, 7,000 m | 38.5 s (want <= 45) | PASS |
| **red**: env A, gauge wants C | 8,150 m | 38.5 s | **FAIL** (start 8,150 m, want 3,500; too slow) |
| **red**: env A, gauge wants D | 8,150 m, 6,971 m | not in 32 s | **FAIL** |
- The existing gauge tests/v69flyin/ri_flyin.gd --row=start still PASSes with C as the default: it flew 929 m in 5 s and the survival clock runs.
- Run the gauge: `godot --headless --fixed-fps 60 --path . --script res://tests/v70flyinstart/flyinstart.gd -- --row=start [--want=A|C|D]`, using the play bat's env. With no --want, it checks the data default.

## What these numbers are not
These are cloud numbers on flat ground with no fog drawn. How high it *feels* through the fog is for Costa to judge on the PC: C is still in thick haze for the first ~16 s, and D shows the ground at once. Option B (2 km out, nose -60) is left out because it failed in N01/v2: the aimed pilot overshoots, and hands-off it dives into the base.
