# AA3B HANDOFF_STOP (15 Dec ~11:22Z, cloud; hard stop at 98 % weekly usage). Fiction: a video game.
Job: AA3 follow-ups (coordinator 11:17Z): (1) the 250-470 ms frame ~8 s after drop-in, (2) the idle garrison thinking ~7.5x a second.
Nothing half-applied: no game file changed in this job. Trees: /home/user/w/ze (= v7e + AA3 diff 4bf10af1c515, plus a scratch _aa3b/tl.gd, not for the stack),
/home/user/w/v7e_base (clean v7e). Cloud trees are lost when the container goes.

## (1) Start-of-run frame: traced, no code fix (rig artifact)
- It is WFXWARM's VULGHOST step (fps/v66/wfxwarm/warm.gd, inner class _process): once the warm-up stages finish and the game camera is on the desert,
  every cov package fires one silent visual shot 25 m ahead plus _bury69 (crash blast + faded wreck copies). Built ON PURPOSE to take the shader build
  at the end of the load (its header: a 1.6 s first-shot freeze moved here).
- Plain headless boot (scratch _aa3b/tl.gd): it fires at frame ~280 (~4.7 s) while the game is still PAUSED under the opening menu (302 ms frame).
  My AA3 rig unpaused the game at once (test helper), so it landed in play. Real play: it lands in play only if the player leaves the menu within ~5 s.
- Next step (PC, cheap): one real boot, note the "WFXWARM ... late package shot drawn" log time vs the menu close / drop-in. If it ever lands after
  control, the fix is to hold the menu/predrop cover until the ghost has fired (no gameplay change). Not demo-critical unless that PC check says so.

## (2) Idle garrison thinking: cause found, fix designed, NOT built
- Cause: Brains.far_think (fps/v66/brains/brains.gd:377) returns the normal 10 Hz interval when pool.nearest_d2 < 0. That value means both
  "no worker answer yet" and "no enemy at all", so with no Amalgam alive (whole minutes between waves) every soldier thinks 10x a second
  (measured: 2 thinks a tick for 16 IDLE UNSC soldiers, ~0.32 ms a think, ~0.6 ms/tick cloud; a think's split in AA3/logs/rig_garrison_split.txt).
- Planned fix (farnone_v70, default ON, PLAY_SAFE `set "REACH_FARNONE_V70=off"`): in far_think, when d2 < 0 AND d.enemies_of(s.team) is empty
  (per-tick cached list; the Amalgam side always has the player proxy), return max(think_t, farthink_s) like a far enemy. Any enemy present = unchanged,
  so a fight's digest is unchanged while both sides are alive.
- Gauge plan: tests/v70farnone (copy of the S4/Z_PERCEPTION 200-fight rig): arm idle = UNSC only, thinks per soldier per second ON ~1 vs off ~10;
  arm react = an enemy spawned 40 m away at t=5 s, every soldier thinks within farthink_s + 0.1 s; arm fight = 200 fight digest ON = off. Red = off.
- Demo-critical: no (perf only: ~0.6 ms/tick cloud between waves).
