# L7 LAPTOP ROWS RUNBOOK (cloud, 13 Dec 2026, delivered 18:22Z). Companion to CRV17C/K3 PC_ROWS.md. Fiction: a video game.

Ranked: the most important rows come first. Times are GUESSES (not measured on the laptop). "ON" = the data default; "red" = the env var shown set to off.
Laptop rules for every row: one Godot at a time (the laptop can't run two desert games), on AC, and no heavy rows while Costa is using it.

## 0. Before EVERY row: the health gate (copy-paste, PowerShell)
```
$ram = [math]::Round((Get-CimInstance Win32_OperatingSystem).FreePhysicalMemory/1MB,1)
$disk = [math]::Round((Get-PSDrive C).Free/1GB,0)
"RAM free $ram GB, C: free $disk GB"
if ($ram -lt 3 -or $disk -lt 100) { "STOP: below the floor (RAM 3 GB / disk 100 GB)" } else { "OK" }
& "$env:USERPROFILE\OneDrive\Project Reach\Claude2\tools\laptop_health.ps1"
```
- Run the row only on `OK` and a laptop_health verdict of OK.
- On PAUSE, wait 10 min and check again. On STOP, end the session and report.
- Joiner rows (1-3): check again AFTER the joiner has loaded. If RAM free is under 3 GB once loaded, write the number down: that is the low-RAM finding the row is for. Then close the joiner.

## The tree (once)
Use a COPY of the laptop master (C:\Users\costa\Project Reach - Laptop\x_sync\source), never the master itself, e.g. C:\v3lap\tree.
Then, from that copy, in a Git Bash or cmd window:
```
git apply MAIN_895bbfae\8d973774_to_895bbfae.diff
git apply CRV17C\I5\STACK_all_v3_on_8d973774.diff
"%GODOT%" --headless --path . --import
```
- The diffs come from the cloud folder copies; L0 copies them flat.
- If git apply refuses, the master is not at 8d973774: report that, don't force it.
- Set GODOT once per cmd window: `set GODOT=%USERPROFILE%\Downloads\Godot_v4.7.2-stable_win64.exe\Godot_v4.7.2-stable_win64_console.exe`
- Per row, give Godot a clean user dir: `set REACH_SETTINGS_DIR=C:\v3lap\run\<row>\settings`, `set REACH_SAVES_ROOT_V53=C:\v3lap\run\<row>\saves`, `set APPDATA=C:\v3lap\run\<row>\appdata` (mkdir them first).

| # | Row (item) | Needs | Est. | Pass looks like |
|---|---|---|---|---|
| 1 | Laptop joiner to the PC host, joiner low-RAM (K3 rows 1-5, E1/B2/A3/A4/A1) | PC host up | 45 min across the 5 rows | each K3 row PASS; joiner RAM free stays >= 3 GB once loaded |
| 2 | Joiner fps next to a Warthog (n21, B3) | PC host | 10 min | joiner fps near the Warthog within ~10% of fps away from it (no drop to 1 fps) |
| 3 | Joiner sees the auto turrets fire (n17, B4 + aatgt_v70) | PC host, Anvil art | 10 min | turrets fire on the joiner's screen; AA missiles turn onto their target |
| 4 | Storm first-strike ABAB (n18): cut (stormwarm ON, 04F off) vs 04F on | art, GPU, fullscreen | 40 min | see below |
| 4b | Storm: what stormwarm costs alone (stormwarm off + 04F off = base) vs the cut | art, GPU, fullscreen | 40 min, after 4 | see below |
| 5 | Boarding family rerun (CRV17B 14 + 14b + 14c) | vehicle art | 15 min | FAMBOARD: PASS (0) |
| 6 | Boost clip from behind (CRV17B 15) | craft art, window | 20 min | MP4 720p < 14 MB, Bombard / Moth / Drawbridge, ON vs off |
| 7 | poolwarm exact cost (CRV17B 10) | survival art, GPU | 25 min | A19 first-arrival frame smaller ON; WFXWARM done-ms ON minus off < 300 ms |
| 8 | Windowed desert boot + settings (F2 loadgate, CRV17/11) | window | 10 min | `DESLOAD lifted after ...(done ...)`, no SCRIPT ERROR; a setting survives a restart |

## Commands
**1. Joiner rows.**
- The PC hosts with its LAN host bat. The laptop joins with `tools\buildloop\bats_lan\SURVIVAL_JOIN.bat` from the tree.
- Run K3 rows 1-5 in order (K3 PC_ROWS.md has the steps, the reds and what pass looks like).
- For each row, also write down the laptop's RAM free (gate 0) at three points: after the join, at the busiest moment of the row, and before quitting.
- Low-RAM row: if RAM free falls under 3 GB, note it with the row number and close the joiner. Don't let Windows page for minutes, because that breaks the PC row too.

**2. n21 Warthog.**
- Joined as above, stand 3 m from a parked Warthog for 30 s, then walk 100 m away for 30 s.
- Read the joiner's fps from the overlay or frame log in both spots.
- Red: none (B3 is a regression check of the lan_15f fix). A drop to about 1 fps means the fix regressed.

**3. n17 turrets.**
- Joined on the Firebase with the Anvil layout. Wait for an air wave and watch the corner turrets from the joiner.
- Expect: shots drawn, and missiles curving onto the craft.
- Red: `set REACH_AATGT_V70=off` on BOTH machines. The missiles then fly straight on the joiner's screen.

**4. Storm ABAB (FPS21 method; 04F + stormwarm).**
- Follow N18\FPS21_HOWTO.txt steps 3-5 exactly (cmd.exe, a fresh APPDATA per run, fullscreen opengl3, 2560x1600 asked; the laptop gives 1920x1078), on this v3 + main tree.
- 04F's switch (Claude1 18:24Z): env `REACH_N18_V70`, data `data/v70/n18.json`, default OFF. The data key is probably `n18_v70`, which is unchecked until the main be98dcaf diff syncs. The tree must be on main be98dcaf or later: check the data file exists before starting.
- Arms for row 4, each set in the cmd window right before its run:
  - A (exactly the cut): `set REACH_STORMWARM_V70=on` (the data default) and `set REACH_N18_V70=off`
  - B (04F added): `set REACH_N18_V70=on`, with stormwarm still `on`
- Order A1 B1 A2 B2 A3 B3, with logs named the same way. Unset both between runs, or close and reopen the window and set GODOT again.
- Check per run: at the start, the log must show which arm is live. If a line names n18/04F, it must say on or off as set. If there is none, record that the arm could not be confirmed from the log.
- Pass (unchanged):
  - B's worst frame at the strike is no worse than A's, and better if the stutter shows in A.
  - Load is under +2.0 s versus A (the N18 laptop bar).
  - Both arms print the STORMWARM_V70 line with N programs and ms.
- Report: `L7-4 PASS|FAIL A worst <ms> / B worst <ms>, load A <s> / B <s>, STORMWARM N <n> <ms>, RAMmin <GB>`.

**4b. What stormwarm costs alone (separate row, after 4).**
- Same method, as an ABAB of the cut against base:
  - A = the cut (`REACH_STORMWARM_V70=on`, `REACH_N18_V70=off`)
  - C = base (`REACH_STORMWARM_V70=off`, `REACH_N18_V70=off`)
  - Order A1 C1 A2 C2 A3 C3.
- Pass (the same rule, with A in B's place): A's worst frame at the strike is no worse than C's, and A's load is under +2.0 s versus C.
- Record the load difference A minus C: that is stormwarm's cost on its own.
- Report: `L7-4b PASS|FAIL A worst <ms> / C worst <ms>, load A <s> / C <s> (stormwarm cost <s>), RAMmin <GB>`.

**5. Boarding (art).**
```
"%GODOT%" --headless --fixed-fps 60 --path . --script res://tests/v70board/g_family.gd
"%GODOT%" --headless --fixed-fps 60 --path . --script res://tests/v70board/ri_famboard.gd -- --veh=all
```
- Expect `FAMILY: PASS`, then `FAMBOARD: PASS (0)`. Leaving a seat is hold E 1.0 s; the gauge does that itself.
- Red 1: `... ri_famboard.gd -- --veh=Coyote --control=no_e` must FAIL, with every BOARD line BAD.
- Red 2: `set REACH_COYOTEBOARD_V70=off`, then `--veh=Coyote`, must give SPAWN BAD.
- Paste the FAMBOARD lines.

**6. Boost clip.**
- Windowed desert. For each craft (Bombard, Moth, Drawbridge), fly level, camera directly behind, then hold boost 3 s.
- Film it ON, then again with `set REACH_BOOSTFX_V70=off`.
- One MP4: 720p, under 14 MB, normal speed, now vs new side by side.
- If 2.6x reads too long or short, the number is BOOST_BURN in fps/v70 boostfx.gd.

**7. poolwarm.**
- Windowed: `"%GODOT%" --path . --script res://tests/v66crash/probe_ship_death.gd -- cicada fatal base`, run as-is (OFF), then again with `set REACH_POOLWARM_V70=on`. Repeat with `dragonfly`.
- Read the A19 LONG frame at the first arrival and the `WFXWARM done in N ms` line.
- Pass: the arrival frame is smaller ON, and done-ms ON minus OFF is under 300 ms. Only then may poolwarm_v70 go true (one data line, Claude1's call).

**8. Windowed boot.**
- `PLAY_DESERT.bat` (windowed). Expect `DESLOAD lifted after N s (done ...)`, with N close to today's laptop load time.
- Change one setting, quit, start again: it must be kept.
- Red: `set REACH_LOADGATE_V70=off` gives the old 120 s cap lift (the same on a fast load).

## Report back (one line per row)
`L7-<n> PASS|FAIL|SKIP <the key numbers> RAMmin <GB> <log path>`

A skipped row needs its reason: no art, PC busy, or below the floor.
