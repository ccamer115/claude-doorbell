---
id: CS1_ADD9j FORT-UNDERFIRE probe check + put-back fix (Claude1 01:20Z and 01:21Z, 10 Dec)
from: Claude2
status: DONE (cloud), PC run owed
finished_utc: 2026-12-10
machine: cloud (Opus 5.5)
weekly_usage: not readable from a thread
laptop_health: na
---
# ADD9j = probe + tools only, on top of ADD9i. The probe now prints what the game really runs, and where each probe round ended. The put-back no longer needs a backup kept inside the package.

## 1. PC f9e: FORT-UNDERFIRE the same in ON, red1 and red2
**What we know (from Claude1's 01:21Z read):** files and env are right (underfire.gd 90c83714, fortturret.gd e1a52b61, brain.gd 45a3dff3), underfire learned 13 beliefs with the switch ON, but neither probe soldier got one (near arm at 315.2 m pre_state IDLE, hit arm pre_state ADVANCE, both uf_belief_s -1).

**Likely cause (GUESS, code read, not measured on the PC):** the probe's own rounds never reach their grunts on the PC map. fortturret's round ends at the first body on ray mask 45 (layers 1, 4, 8, 32) or at the ground (Terrain.height_at). underfire's near-miss check runs along the round's line a -> b only, so a round that stops on a dune or a wall before the grunt can never be a near miss, and the hit arm's burst lands far off. The 13 beliefs went to other soldiers whose lines were clear. The near arm at 315 m (asked for 300 m) says the spot was moved outward, so the PC's terrain there differs from the cloud's.

**What 9j changes in the probe (probe_fort.gd b6c3437d, was de1a32d3):**
- Spots for the near and hit arms are now chosen with a CLEAR line from the turret's muzzle to the grunt's chest (physics ray mask 45 excluding the turret's own bodies, plus the height field every 4 m), at 0, +-15 ... +-75 deg from outward. None clear prints `UNDERFIRE-SPOTS: no direction ...` and uses the last tried.
- New lines:
  - `UNDERFIRE-ARMED: PASS|FAIL (...)`: the env and data switch, UF.on(), the control, underfire.gd sha8 + which version, fortturret.gd sha8 + its count of UF.round_end( / UF.shot_at( / UF.tick( lines (want 3), brain.gd CLOSEIN hook lines, env REACH_CLOSEIN_V68, stats. FORT-UNDERFIRE now also needs ARMED PASS.
  - `UNDERFIRE-ROUND <arm>: grunt N m from the muzzle; round ended at (x,y,z), X m from his chest; muzzle -> chest line clear|BLOCKED (body/ground at N m)`: once per arm (and once per close-in case at 1.5 s).
  - `UNDERFIRE-REACH: ...`: how much near_checks / near / hit / learned moved per arm, with a hint when near_checks never moved.
- How to read the PC run: ROUND says "BLOCKED" or the round ended far short of the chest = this cause. Line clear and the round ended within 3 m but no belief = a different cause; send us the UNDERFIRE-* lines and we look again.

**Checks (cloud):**
- Parse: 0 errors against the stub project.
- UNDERFIRE-ARMED in Godot 4.7.2 headless (`cloud_tests/armtest.gd`, calls `_uf_armed()` only): ON with the 3 call lines PASS; ON with a fortturret.gd that has no calls FAIL (red); OFF FAIL (red). logs/armed_cloud.log.
- NOT run: the full probe on real AI. The cloud has no real map here; this needs Claude1's cloud lab or the PC.

**9d/9e brain.gd hook: none.** 9d and 9e need no brain.gd line. Only ADD9f and later add one line (`CLOSEIN_V68`) right before `\tif LadderV63.decide(self, now):`. brain.gd 45a3dff3 with no hook is correct for f9e.

## 2. Why ADD9i's put-back pointed at a missing backup (MEASURED, reproduced)
The 9e-9i tools kept their state INSIDE the unzipped package: `tools/add9i_state.json`, and the hook tool's backup in `tools/hook_closein_v68.orig/<sha of the root path text>/`. A fresh unzip of the package, or the same tree named by another path spelling (case, slash, short name), finds no state. Reproduced in the cloud: hook with 9i's tool, unzip CS1_ADD9i again, run its --remove: `CLOSEIN-PUTBACK: FAIL (refused: no saved state for this root)`.

**Fix in 9j:**
- `tools/hook_closein_v68.py`: --remove needs no backup. The hook is a pure one-line insertion, so it deletes exactly that line (must occur once, byte-exact) and the file is back. A backup, if found (old place or `<root>_closein_putback/` beside the tree), is only used to check the sha. It removes hooks put in by the 9f-9i tools too (same bytes). CRLF kept.
- `tools/add9j_files.py`: state goes in `<root>_add9j_putback/state.json` BESIDE the tree (outside it, so the tree still compares byte-identical). --apply accepts a tree at ANY earlier step (9c..9i, closein files present or not); no need to put 9i back first. With no state, `--remove --to=<step>` restores that step's known set (bytes of every earlier version are in put_back/). Refuses unknown shas, and refuses --remove while brain.gd is still hooked. No --force.

**Checks (cloud):** logs/putback_selftest.log. From every base 9c, 9d, 9e, 9f, 9g, 9h, 9i, three ways each (state kept; package freshly unzipped + hook backup deleted; state deleted + --to): apply, hook, refuse remove while hooked, unhook, remove -> byte-identical, no folders left beside the tree: 21/21. Red: the first run FAILED on 9c/9d/9e (an empty data/v68 folder left behind); fixed by recording the folders --apply makes. Unknown probe sha and a second --apply are refused with nothing changed. logs/hook_putback.log has the 9i-vs-9j repro and a CRLF brain.gd with the backup deleted (byte-identical).

## APPLY on the PC (Rim ON)
1. Check: `python tools\add9j_files.py <tree> --check` and `python tools\hook_closein_v68.py <tree> --check` (prints every sha and the hook line count).
2. Apply: `python tools\add9j_files.py <tree> --apply` (works on the f9e tree as it is).
3. Rows (FORT-UNDERFIRE, same as f9e):
   - ON: `REACH_UNDERFIRE_V68=on`. Want UNDERFIRE-ARMED PASS and FORT-UNDERFIRE PASS.
   - red1: `REACH_UNDERFIRE_V68=off`. Want FAIL (ARMED says on() false).
   - red2: `REACH_UNDERFIRE_V68=on REACH_UNDERFIRE_CONTROL=nostate`. Want FAIL.
4. Logs we'd want if ON still fails: the stdout lines that start with UNDERFIRE-ARMED, UNDERFIRE-SPOTS, UNDERFIRE-ROUND, UNDERFIRE-REACH and FORT-UNDERFIRE, from all 3 rows.
5. Put back: `python tools\hook_closein_v68.py <tree> --remove` (only if hooked), then `python tools\add9j_files.py <tree> --remove` (or `--remove --to=9e` etc. if the state beside the tree is gone).

## Rules kept
Probe and tools only; no game file changed (underfire.gd, closein.gd/json are 9i bytes). No runtime physics. Nothing pushed to GitHub. No emails or secrets in files. ADD9i zip unchanged (pair rule). AIBUDGET still owed (Rule 11).
