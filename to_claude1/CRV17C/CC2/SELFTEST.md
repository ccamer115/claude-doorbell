# CC2 self-test (cloud, 13 Dec ~20:30Z). Fiction: a video game.
Tree: v3 + main 895bbfae + N1b + diff-03 + seatbool (the cut), Godot 4.7.2 headless.

## 1. All 58 switches planted, one at a time (selftest/selftest.py)
- **The fault:** "the bug happens while switch X reads ON". The answer each round comes from a real Godot run of the cut tree with that round's BISECT_ROUND.env. `selftest/allprobe.gd` calls every switch's own reader, the same reader the game uses, found by I2's playsafe_gate reader_for.
- **What it proves:** the halving logic, the dependency rule, and that every round's off line reaches the real reader.
- **Result: CC2SELF PASS.** 58 planted, 58 found right. Worst case: **6 halving rounds** (52 switches) or 5 (6 switches), plus the round-0 proof run. Log: logs/selftest_58_planted.txt.
- **Red control** (`--red`: every answer inverted, 5 switches): **FAIL**, 0 of 5 found. The kit can't "find" a culprit when given wrong answers; it names another switch. Log: logs/selftest_red_inverted.txt.
- **A bug that this caught in the kit itself:** the first version kept a switch and the switch it needs in one unsplittable block. That looped on the 4 pairs (8 BAD), and then took 7 rounds. Fixed by ordering children before parents: a half may turn a child off alone, never a parent while its child stays on. After the fix: 58/58 found in 6 rounds or fewer.

## 2. A real code fault in the real game (selftest/real_bisect.sh + real_repro.sh)
- **The plant:** in a throwaway worktree only, a push_error in fps/v68/edgecaps/edgecaps.gd that runs while edgecapsbuilt_v70 reads ON (the Anvil layout build at desert load).
- **The repro:** boot the desert as a LAN host (I7 soak_pair.gd) with the round's env until "SOAK host loaded", then grep for the error.
- **Result:**
  - Round 0 (all off): clean.
  - Rounds 1-5: bug.
  - Round 6: clean.
  - **DONE after 6 halving rounds: culprit edgecapsbuilt_v70.** About 30 s per round here.
  
  Log: logs/real_game_plant_edgecapsbuilt.txt.

## Not tested here
- Windows: the generated BISECT_ROUND.bat (CRLF, set lines + `call "%~dp0PLAY.bat" %*`) has not been run on the PC.
- Two culprits at once (see the bisect.md limits).
