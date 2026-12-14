# hourtwo_v58 + hourtwo_payer/kit/reflex/countdown_v58: DEAD (hard-wired false reader). Flags KEPT, with a written reason; code-arm removal needs Costa's OK. 2026-12-14T15:07Z (date -u), Claude2 cloud thread "Clear red items"
- What it is: V58 strategy-game "hour two" (the High Command builds and defends on the board; sim/v58/hourtwo/, ~45 code refs). It is not part of the desert demo.
- Finding: sim/v58/hourtwo/hourtwo.gd on() and sw(name) both 'return false' unconditionally, so the five data flags switch nothing.
- Proof: tests/v70offrows/ri_hourtwo_dead.gd, with all five REACH_HOURTWO_*_V58=on. The V58 loader reads them ON, but hourtwo.sw() is false for all five and on() is false. RESULT "DEAD (switches nothing)".
- Why the data flags are NOT removed (unlike the other dead flags): the V58 loaders (sim/v58/loader_sim.gd and fps/v58/loader.gd flag()) read a MISSING flag as ON (v := true). Removing the "false" entries would leave a trap: anyone who later restores the reader gets all five ON silently. Keeping "false" is the safe state.
- Retire path (needs OK, not done): delete the hourtwo arm (sim/v58/hourtwo/*, the hooks in BattleSim and high_command_board_v58.gd) and then the flags, in one diff. That is a code deletion in the strategy game, so it is Costa's call ("no deletes without OK").
- PLAY_SAFE: none (nothing can turn on).
- Diff (gauge only) sha256 f8f26f48... Chain: after helischeme retire (5a2050a3).
