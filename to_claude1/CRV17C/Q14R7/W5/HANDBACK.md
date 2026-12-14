---
id: QUEUE_NEXT REFILL 7 W5 (remaining sound swap + v70_sound_approved over the full tree)
from: Claude2
status: DONE (PC listen row from the n60 redo still owed)
finished_utc: 2026-12-14 20:16Z
machine: cloud
---
# W5: no V70 sound falls back to a rip any more; the approved-sound gate PASSes over the whole stack tree and now inventories every sound reference in the tree
Fiction: a video game. Base: PC main cdd5b0f4 + the approved-sounds redo (stack v2 item 44, sndapproved_redo_on_cdd5b0f4.diff 260718a1).

## Where things stood (read, not assumed)
- craftgunsnd_v70 + basegunsnd_v70 swap is ALREADY done by the 19:29Z redo (Q28/n60/redo/on_cdd5b0f4), which is item 44 of REVIEW_STACK v2
  and flips both switches back ON on cdd5b0f4. Their slots: shot = s4g:br_c (Costa's battle-rifle pick), base burst hit = lib:SNS24-0146,
  craft round hit = lib:SNS24-0469. All approved.
- Sweep of every V70 sound reference on cdd5b0f4 + integration2 (346 files) and every stack-v2 diff landed after it (hogsalvo, R2M, U3-U9,
  space removals, warnsweep3, pointsfresh, squadowner): no new sound reference anywhere. The only V70 references still playing a file that
  is not approved were:
  1. the 4 approvedsnd_v70 'else' rows (hit_hull, hit, impact_metal, impact_crate) falling back to snd04_hull_kinetic_light_B (Starsector rip)
     whenever SNS24-0468/0469/0090 is missing;
  2. the 3 footstep/landing rows (step_metal, step_crate, land -> SFX-STEPS concrete rips), which are 3 of the 6 spots waiting on Costa's picks.

## Fix (w5_sndnorip_on_cdd5b0f4_redo.diff, sha ed3ddae5, 3 files, git apply --check clean on cdd5b0f4+redo and on cdd5b0f4+integration2)
- data/v70/approvedsnd.json: the 4 rip 'else' values -> "" (a lib file not copied in = silence, the same rule the redo uses for the gun slots).
  No audible change on the PC: SNS24-0468/0469/0090 are on main (assets/approvedsnd/SHA256.txt + .import), so 'else' never played there.
- tools/rules/v70_sound_approved.py: the 'else' pair is no longer KNOWN (a rip 'else' anywhere in the map is RED again; KNOWN 4 -> 3);
  selftest gets red 3 (rip 'else' planted back -> FAIL); new `--tree [--tsv out]` = the check, then every res:// sound reference in
  fps/data/scenes/assets classified V70 (gated) or LEGACY (outside the V70 switches, ruling-B placeholders, counted and listed, not gated).
- tests/v70approvedsnd/g_swap.gd: new row SWAP-NORIP (no lib row falls back to a non-approved file).
- Six spots awaiting Costa's picks are left exactly as they were: base gun shot + craft gun shot = stand-in br_c; jump, tyre scrub, UI hover =
  silent; metal/crate footsteps + landing = the existing ruling-B placeholders (J-20261214-15), still printed as KNOWN. No new sound, nothing
  AI-generated, no mech_click / mech_switch.

## Checks (logs/)
| check | result |
|---|---|
| gate, cdd5b0f4 + redo + W5 | PASS: 66 approved plays, 3 known, 0 unapproved |
| gate, cdd5b0f4 + integration2 + W5 (full stack tree) | PASS, same counts |
| RED: same tree, W5 gate on the old approvedsnd data | FAIL 1 (approvedsnd 'else' plays snd04_hull_kinetic_light_B) |
| gate --selftest | PASS (clean PASS; planted gd ref, rip slot, rip else all FAIL) |
| gate --strict | FAIL 3 = the 3 footstep/landing spots waiting on Costa (expected) |
| gate --tree | 260 refs: V70 61 (47 approved, 6 lines = the 3 KNOWN rows, 8 silent, 0 NOT); LEGACY 199 (96 distinct legacy files: SND-04 bank, rips in v58/v64 feel profiles; Costa ruling B keeps them as placeholders, out of W5 scope). List: logs/tree_sound_refs.tsv |
| g_swap gauge ON (headless, real Godot 4.7.2) | APPROVEDSND-SWAP PASS 7/7 incl. SWAP-NORIP |
| g_swap RED (old data) | FAIL 1: SWAP-NORIP lists the 4 rip fallbacks |
| g_swap switch off (PLAY_SAFE) | FAIL 4 as designed (old code-made sounds back) |
| exledger / swreg / dupkeys | GREEN (exledger 509 entries, one fewer SNDGATE row) / GREEN / GREEN |
| warnscan gate | 0 new warnings in W5's files (the 9 RED lines on the integration2 tree are pre-existing ones warnsweep3 fixes in stack v2) |
basegunsnd/craftgunsnd gauges: not re-run here (W5 touches neither switch's code or data, and the cloud tree here has no craft art stand-ins so
the game boots without craft); their PASS + reds on cdd5b0f4 + redo stand from 19:29Z (Q28/n60/redo/on_cdd5b0f4/gauge_lines.txt).

## PLAY_SAFE
`set "REACH_APPROVEDSND_V70=off"` (already line 321 of PLAY_SAFE_cdd5b0f4_full.bat). Gun lines unchanged: REACH_BASEGUNSND_V70=off, REACH_CRAFTGUNSND_V70=off.

## Ready to fold in on the PC
Apply after stack v2 item 44: `git apply w5_sndnorip_on_cdd5b0f4_redo.diff`. Add `python -I tools/rules/v70_sound_approved.py` (and `--tree`)
to the gate run. PC listen row (from the redo): Moth near Firebase Command shots = br_c, bursts = SNS24-0146, AI craft hits = SNS24-0469.

## Questions for Costa (already on Q28/n60/redo/NEEDS_COSTA.md, nothing new)
Picks for the 6 spots: base-gun shot, craft-gun shot, footsteps (metal/crate), landing, jump, tyre scrub, UI hover.
