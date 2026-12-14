# SURVPICK: Standard / Hard / Legend picker in the host lobby (survpick_v70, ON)
Base: fec5a422 + REVIEW_STACK + vff_fix 01-05 + FALLGUARD v2 + R2M ANSWERS (d6dbe4e1). Diff `SURVPICK_on_fec5a422_after_R2M_ANSWERS.diff` (5 files, +272, no deletions).
PLAY_SAFE: `set "REACH_SURVPICK_V70=off"` (off = no picker; the lobby is unchanged).

## Finding
No survival difficulty menu existed. Standard and Hard were launch settings only (REACH_SURVIVAL_DIFFICULTY), the same as Legend. The only pre-game screen is the LAN lobby, where the host presses Start.

## What shipped
- The host's lobby has a "Difficulty: Standard / Hard / Legend" picker beside Start. Its list is whatever values.difficulty holds; Legend comes from survlegend_v70.
- A pick re-lays the table through surv.gd's own doc() and _apply_difficulty (the same path as the launch setting) and rebuilds the director's wave plan. The AI tier (aidiff_v70) follows the pick by itself.
- A pick is refused once the run clock has started, and the picker snaps back. The picker hides after Start.
- Joiners get no picker, because the host runs the director.
- Solo play has no lobby, so the launch setting is still the only way there. A solo start screen would be a separate item if wanted.
- The hook is 1 line in fps/v67/net/lobby.gd `_build`, plus visibility in `_refresh` and `_on_started`.

## Checks (cloud)
Gauge `tests/v70survpick/g_survpick.gd` (real director plan, real lobby, stub session): 6/6 PASS, rc 0.
- SP1: the picker lists exactly Standard, Hard, Legend, beside Start.
- SP2: Legend gives the Legend first wave (3 Highborn + 2 Hedgers), 29 launches, aidiff tier legend.
- SP3: Hard gives Hard's first wave (4 Highborn).
- SP4: back to Standard, the plan equals the booted plan (24).
- SP5: after the clock starts, the pick is refused.
- SP6: the picker is hidden after Start and for a joiner.

Red: REACH_SURVPICK_V70=off makes SP1 fail (picker missing), rc 1.

Real LAN host boot (desert survival) with the picker gave no new script errors. One `release_focus` engine error at Start is in the OFF run too (lobby `_on_started`, already on base).

Other gates:
- boot_world ON vs OFF identical (272a6d2c).
- warnscan GREEN. My stub signals first tripped 4 unused-signal warnings; fixed.
- swreg GREEN, dupkeys GREEN.

## Owed
- PC/laptop eyes-on: pick Legend in a real host lobby, then Start. The end screen should say "Legend".
- The joiner's end-screen label reads the joiner's own setting. It is not checked here.
