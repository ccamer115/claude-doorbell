# CC2 HANDOFF_STOP (11:22Z 15 Dec, 98% usage hard stop). Demo-critical: medium (late join is a demo path; no bug found yet that blocks it).

## State: measuring, no fix built, nothing half-applied to game code.
- Rig (tests only): wip/jl_probe.gd + wip/jl_lan.sh = the CC1 copies (CC1_flipscan_on_40c89b29.diff, new files tests/v70joinerlean/) plus a late-join mode:
  JL_LATE=1 -> host starts alone, skips its fly-in (DropInV67.finish(true)), tops the field up to JL_ALIVE (140) with Covenant squads 120-400 m out,
  prints "JL host late ready", jl_lan.sh only then launches the joiners; JLNETS rows add this second's top 3 payload types; joiner prints
  JLLATEF (frames over 50 ms) and JLLATES (worst frame per second) for its first 10 s.
- Run: `bash tests/v70joinerlean/jl_lan.sh cc2a 27611 1 JL_LATE=1 JL_NET=1 JL_S=100 REACH_SURVIVAL_START_S=360` (GODOT exported). ~10 min in cloud.
- Tree /home/user/w/v7d (cloud container, will be lost): 40c89b29 + CC1 working changes.

## First measurement (run cc2a, logs/ here; cloud, headless joiner, 1 joiner, 140 alive; host clock was held at 360 that run, fixed in wip for run cc2b)
- Joiner in the game 18 s after launch (headless: no load screen; a windowed PC row is owed).
- Joiner first frame after "in the game" = 972 ms, then 113 ms; a 353 ms frame at 5.3 s; 25 frames over 50 ms in the first 10 s (s8-s9 many 50-105 ms frames).
- Host burst on join: 106 KB/s in second 2 (ty47 = 90 KB, the snapshot type), 40 KB/s in second 1, then about 6 KB/s.
- Worst spike = the joiner's 972 ms first frame (not yet traced; next step: JL_PROF-style per-script timer on the joiner for its first 2 s, or print_stack timing around world._on_welcome / first T_SNAP apply).
- 43 host SCRIPT ERRORs "Invalid access to property 'position' on null" in cc2a: not traced (cc2b log adds the "at:" lines).

## Next step
1. Read logs/jl_cc2b_* in the tree if still there (run with the clock fix), else rerun cc2b.
2. Trace the 972 ms first frame on the joiner; fix behind cc2<name>_v70 ON + PLAY_SAFE line + red + gauge.
