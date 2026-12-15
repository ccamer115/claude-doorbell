---
id: REFILL19 I5 (joiner first 60 s smoke)
from: Claude2
status: DONE
finished_utc: 2026-12-15 04:46Z
machine: cloud
weekly_usage: not visible from a cloud thread
laptop_health: na (cloud)
---
# I5: a LAN joiner's first 60 s on a real ENet pair (v7b). One real bug found and fixed (hostgone_v70 ON). Everything else is a cloud artefact or a PC row.

## What was done (measured vs guessed)
New smoke `tests/v70joiner60/j60_pair.sh <label> <port> [KEY=VAL]`. It runs host + joiner as two real processes on 127.0.0.1 with the shipped SURVIVAL_JOIN.bat env, tree = v7b 6ed11501.
- Modes: `J60_MODE=lobby` (the joiner joins, then the host starts), `late` (the host plays 60 s alone, then the joiner joins), `hostquit` (the hostgone gauge).
- `J60_WINDOWED=1` runs the joiner in a window (Xvfb, Mesa llvmpipe, GL compatibility), so it goes through the real load screen and saves JPEGs.
- What it records for the joiner, from the load-screen lift through the next 60 s: every frame over 50 ms; camera changes or jumps; fog density jumps; body teleports; seat changes; node bursts; HUD controls appearing or vanishing; when the player spawns.
- What it records for the host: its frames over 50 ms from game start.

Measured results (rows J60-LOAD / SPAWN / HITCH / HUD / HOST):

| run | load | spawn | joiner frames | host |
|---|---|---|---|---|
| lobby, headless | lifted at game start | 0.3 s | mean 8.6 ms; 2 over 50 ms (140, 55 ms) on the first frames | PASS |
| late, headless | 0.8 s after the welcome | 0.3 s | first frame 769 ms = FIRSTSHOT "serve" warm (headless has no load screen, so it runs in the first frame); then about 8 ms | PASS |
| late, windowed | 140 s load screen (software GPU) | 1.9 s | software-rendered, about 300 to 400 ms a frame (not a PC number) | PASS |
| lobby, windowed | 135 s load screen | 3.1 s | same as above | PASS |

## What pops or stutters (the list)
1. **BUG, fixed: false "joining again" when the host quits.**
   - What happened: whenever the host closed a started game, the joiner was first told "the host closed the game". In the same network pump, the EARLYJOIN path then replaced it with "lost the host while it loads: joining again (#1)". That retry never runs once the game has started, because its timer requires `not is_started`. So every joiner whose host quit saw a false message.
   - How it was found: the first windowed late run, where the harness host quit during the joiner's long load (sheet `sheets/late_windowed_harness_hostquit_first_run.jpg`). It also reproduces headless.
   - Fix: `hostgone_v70`, ON. In a started game, the pump's closed-link check uses the started-game path, once ("the host closed the game", then stop). Before the start, EARLYJOIN behaves exactly as before.
2. **Esc menu on the first frame after the load screen lifts** (both windowed sheets, `win_00.0`). The game starts with `paused` set and the menu open ("Esc closes the menu. The world keeps running."). The harness closes it; a real player would have to press Esc. Probably intended (mouse capture), but **for Costa to rule**.
3. **Late-join first-frame hitch** (769 ms headless): this is the FIRSTSHOT serve warm. In a windowed client it runs behind the load screen (`desload.gd` waits for it), so a player doesn't see it. Cloud artefact; the PC row below confirms.
4. **Host stutter about 60 s into a run** (25 frames of 165 to 215 ms over 4 s). The same thing happens with the host alone before any joiner (late mode: game 62 to 66 s). It is the unflown fly-in Pelican crashing (FLYIN crash at 63.1 s). Harness artefact: nobody flies the host's Drawbridge. Not joiner-related.
5. Seen, not bugs:
   - The windowed late joiner was killed at 33 s while standing still at the spawn, then redeployed (`win_45.3` shows KILLED). That is survival fire on an idle player.
   - No fog jumps (one fog set at lift, 0.00042).
   - No camera jumps except the death cam.
   - The HUD appears all at once at lift; no control popped later.

## Where it is
/mnt/project-files/CRV17C/QUEUE_NEXT/I5_JOINER60/
- Code-only diff (to fold): `hostgone_joiner60_codeonly_on_v7b_6ed11501.diff` (sha 675c1d46). It also applies to my v7c tree.
- Full diff: `hostgone_joiner60_full_on_v7b_6ed11501.diff` (30a7df06).
- `swreg_entry_hostgone_v70.json`; merge it by key, next to hostlost_v70.
- `PLAY_SAFE_add_HOSTGONE.txt` (`set "REACH_HOSTGONE_V70=off"`; it goes after the HOSTLOST line).
- `sheets/` (lobby_windowed, late_windowed, the first-run hostquit sheet).
- `logs/` (headless logs, plus windowed logs filtered of the cloud's missing-art errors).
- Tree: /home/user/w/j60 (v7b + 3 commits, HEAD 12464681).

## Checks run
- J60-HOSTQUIT ON: PASS. Messages shown: ["the host closed the game"], early_rejoins 0, link none.
- Red `REACH_HOSTGONE_V70=off`: FAIL, as it should. Last message "lost the host while it loads: joining again (#1)", early_rejoins 1.
- Gates on v7b + bat (v7b bat + HOSTGONE line): swreg GREEN, playsafe_gate GREEN (254 switches, hostgone OK), dupkeys GREEN, warnscan GREEN (0 new).
- Not re-proven: the pre-start EARLYJOIN retry. tests/v69lan/early_pair.gd no longer drops the link with a 40 s freeze, because the joiner now uses the 120 s load-time timeout; this is stale on v7b before my change too. My change is a no-op before the start (`skip_retry(false)` returns false). That is reasoned from the code, not measured on the pair.

## PC rows owed
- **R-J60-PC**: windowed joiner on a real GPU, lobby and late: `J60_WINDOWED=1` needs xvfb on Linux, so on Windows run the joiner windowed with `J60_SHOTS=<dir>`. Expect: J60-HITCH PASS (no frame over 250 ms after the lift), and the shots show no pop. It also confirms item 3 (the late-join warm stays behind the load screen).
- Frame cost of hostgone: none. It is one bool check on a link that has already failed; no per-frame work.

## Costa said
- (none in this job)

## Questions
1. Item 2: should a joiner land with the Esc menu open after the load screen, or go straight into play?
