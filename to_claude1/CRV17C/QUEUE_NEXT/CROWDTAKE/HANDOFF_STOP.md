# CROWDTAKE (crowdfast_v70): HANDOFF at the 98% hard stop (15 Dec ~11:25Z). Not demo-critical; it is a perf win only.
State: code written, NOT TESTED. The first gauge run failed to compile (a `const` PackedFloat32Array is not a constant expression). Fixed to a member
`var _CF_EMPTY` after the stop, not re-run. The run's 3 GB log of parse errors was deleted.
- Diff: crowdfast_WIP_UNTESTED_on_ct3_vfix.diff (on v7e + the K4_CT3 trio). It touches fps/v66/crowd/crowd.gd and fps/merge02/soldier.gd, and adds
  fps/v70/crowdfast/crowdfast.gd, data/v70/crowdfast.json (ON) and tests/v70crowdfast/cf_fight.gd.
- Cloud tree: /tmp/wt_m40 (working copy). It also holds the uncommitted BB5 snapperc files; never `git add -A` there.
- Idea: crowd.take appended each far soldier's row to a copy of the whole list (the Dictionary still held it, so COW gave O(n^2) per drawn
  frame); now the list lets go first and the row is pushed in place. Plus the camera frame in a member (not meta) and the soldier keeps its
  crowd node.
Next steps:
1. `REACH_CROWDFAST_V70=on|off godot --headless --fixed-fps 60 --path . --script res://tests/v70crowdfast/cf_fight.gd -- --n=200 --warm=5 --secs=20 --prof`
   (redirect to a file and WATCH ITS SIZE). Both digests (fight + crowd) must match; compare take_us_per_frame.
2. Red: REACH_CROWDFAST_CONTROL=drop -> the crowd digest differs. Write run.sh (CROWD-SAME), a swreg entry, a PLAY_SAFE line (REACH_CROWDFAST_V70=off), and the hdr gate.
3. Then the native hold grid (spread.clear_goal _hg_build, ~0.5 ms), the coordinator's second item. Not started.
